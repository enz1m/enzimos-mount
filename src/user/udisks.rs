//! Drives through UDisks2.
//!
//! The inventory is rebuilt from `GetManagedObjects` after any UDisks2 signal
//! (debounced), which keeps it correct without incremental bookkeeping. Mount,
//! unmount, unlock, eject and power-off are UDisks2 calls, so its polkit rules
//! decide what an active local user may do without a password.

mod backup_mounts;

use crate::api::{Item, Kind, State};
use crate::error::{Error, Result};
use futures_util::StreamExt;
use std::collections::HashMap;
use std::path::{Path, PathBuf};
use std::time::Duration;
use zbus::{OwnedObjectPath, OwnedVariant, Variant};

/// UDisks2 bus name.
pub const UDISKS: &str = "org.freedesktop.UDisks2";
const ROOT: &str = "/org/freedesktop/UDisks2";
/// Deadline for a UDisks2 action, which may wait for an administrator password.
/// Unmounting, locking, ejecting and powering off have none: they end when the
/// drive has everything written, and giving up would not stop the writing.
pub const ACTION_TIMEOUT: Duration = Duration::from_secs(150);
/// Deadline for formatting (a quick format; large NTFS or ext4 drives take a while).
pub const FORMAT_TIMEOUT: Duration = Duration::from_secs(600);

/// File systems offered for formatting, with their MBR partition type.
pub const FORMATS: [(&str, &str); 4] = [
    ("exfat", "0x07"),
    ("vfat", "0x0c"),
    ("ntfs", "0x07"),
    ("ext4", "0x83"),
];

/// The file systems of ordinary drives that may be erased for backups.
const ORDINARY: [&str; 6] = ["exfat", "vfat", "ntfs", "ext2", "ext3", "ext4"];

/// The largest EFI system partition that is taken for a mere addition to the
/// one volume of a drive.
const SMALL_EFI: u64 = 1 << 30;

/// The GPT partition type of the volume for backups.
const LINUX_DATA: &str = "0fc63daf-8483-4772-8e79-3d69d8477de4";

/// The GPT partition attribute that keeps desktops from mounting a volume by
/// themselves.
const NO_AUTOMOUNT: u64 = 1 << 63;

/// The name of the volume for backups.
const BACKUPS: &str = "Backups";

/// The GPT name of its partition. It marks a drive whose preparation didn't
/// finish.
const PARTITION: &str = "enzimOS Backups";

/// A volume label valid for file system `fs` (empty means none).
#[must_use]
pub fn valid_label(fs: &str, label: &str) -> bool {
    if label.chars().any(char::is_control) {
        return false;
    }
    match fs {
        // FAT labels are short, upper-case ASCII without these characters.
        "vfat" => {
            label.len() <= 11
                && label.is_ascii()
                && !label.contains([
                    '"', '*', '+', ',', '.', '/', ':', ';', '<', '=', '>', '?', '[', '\\', ']', '|',
                ])
        }
        "exfat" => label.encode_utf16().count() <= 15,
        "ntfs" => label.encode_utf16().count() <= 32,
        "ext4" => label.len() <= 16,
        _ => false,
    }
}

/// Interfaces and properties of one object.
pub type Interfaces = HashMap<String, HashMap<String, OwnedVariant>>;
/// All UDisks2 objects.
pub type Objects = HashMap<OwnedObjectPath, Interfaces>;

/// Partition types never offered: EFI system, Microsoft reserved, Windows
/// recovery, BIOS boot, Linux swap (GPT), and their MBR equivalents.
const HIDDEN_PARTITION_TYPES: [&str; 8] = [
    "c12a7328-f81f-11d2-ba4b-00a0c93ec93b",
    "e3c9e316-0b5c-4db8-817d-f92df00215ae",
    "de94bba4-06d1-4d40-a16a-bfd50179d6ac",
    "21686148-6449-6e6f-744e-656564454649",
    "0657fd6d-a4ab-43c4-84e5-0933c84b4f4f",
    "0xef",
    "0x27",
    "0x82",
];

fn prop<'a>(o: &'a Interfaces, iface: &str, key: &str) -> Option<&'a OwnedVariant> {
    o.get(&format!("org.freedesktop.UDisks2.{iface}"))?.get(key)
}

fn has(o: &Interfaces, iface: &str) -> bool {
    o.contains_key(&format!("org.freedesktop.UDisks2.{iface}"))
}

fn flag(o: &Interfaces, iface: &str, key: &str) -> bool {
    prop(o, iface, key)
        .and_then(|v| v.downcast_ref::<bool>().ok())
        .unwrap_or(false)
}

fn text(o: &Interfaces, iface: &str, key: &str) -> String {
    prop(o, iface, key)
        .and_then(|v| v.downcast_ref::<&str>().ok().map(str::to_owned))
        .unwrap_or_default()
}

fn number(o: &Interfaces, iface: &str, key: &str) -> u64 {
    prop(o, iface, key)
        .and_then(|v| v.downcast_ref::<u64>().ok())
        .unwrap_or(0)
}

fn number32(o: &Interfaces, iface: &str, key: &str) -> Option<u32> {
    prop(o, iface, key).and_then(|v| v.downcast_ref::<u32>().ok())
}

fn object(o: &Interfaces, iface: &str, key: &str) -> Option<OwnedObjectPath> {
    prop(o, iface, key)
        .and_then(|v| OwnedObjectPath::try_from(v.try_clone().ok()?).ok())
        .filter(|p| p.as_str() != "/")
}

fn byte_string(bytes: &[u8]) -> String {
    let end = bytes.iter().position(|b| *b == 0).unwrap_or(bytes.len());
    String::from_utf8_lossy(&bytes[..end]).into_owned()
}

fn device(o: &Interfaces) -> Option<PathBuf> {
    let raw = prop(o, "Block", "PreferredDevice").or_else(|| prop(o, "Block", "Device"))?;
    let bytes = <Vec<u8>>::try_from(raw.try_clone().ok()?).ok()?;
    let text = byte_string(&bytes);
    (!text.is_empty()).then(|| PathBuf::from(text))
}

/// Mount points of the `Filesystem` interface of `o`.
#[must_use]
pub fn mount_points(o: &Interfaces) -> Vec<PathBuf> {
    prop(o, "Filesystem", "MountPoints")
        .and_then(|v| <Vec<Vec<u8>>>::try_from(v.try_clone().ok()?).ok())
        .unwrap_or_default()
        .iter()
        .map(|b| PathBuf::from(byte_string(b)))
        .filter(|p| !p.as_os_str().is_empty())
        .collect()
}

/// A mount the desktop presents, as opposed to a system mount such as `/home`.
#[must_use]
pub fn is_media_mount(path: &Path) -> bool {
    path.starts_with("/run/media") || path.starts_with("/media") || path.starts_with("/mnt")
}

fn basename(path: &OwnedObjectPath) -> &str {
    path.as_str().rsplit('/').next().unwrap_or_default()
}

/// Human size, base 10 like drive vendors print it.
#[must_use]
pub fn format_size(bytes: u64) -> String {
    const UNITS: [&str; 5] = ["bytes", "kB", "MB", "GB", "TB"];
    let mut value = bytes as f64;
    let mut unit = 0;
    while value >= 1000.0 && unit + 1 < UNITS.len() {
        value /= 1000.0;
        unit += 1;
    }
    if unit == 0 {
        return crate::tr!(
            "size-bytes",
            count = usize::try_from(bytes).unwrap_or(usize::MAX)
        );
    }
    let number = if value >= 10.0 {
        format!("{value:.0}")
    } else {
        format!("{value:.1}").replace('.', &crate::tr!("number-decimal-separator"))
    };
    format!("{number} {}", UNITS[unit])
}

/// Item identity for a block object.
#[must_use]
pub fn block_id(path: &OwnedObjectPath) -> String {
    format!("block:{}", basename(path))
}

// Protect the entire drive even if the mounted volume is hidden, or is
// the cleartext mapping of a partition with no mount point of its own.
pub(super) fn protected_drives(objects: &Objects) -> std::collections::HashSet<OwnedObjectPath> {
    let mut protected = std::collections::HashSet::new();
    for o in objects.values() {
        if !flag(o, "Swapspace", "Active")
            && !mount_points(o).iter().any(|p| !is_media_mount(p))
            && !matches!(
                text(o, "Block", "IdType").as_str(),
                "LVM2_member" | "linux_raid_member"
            )
        {
            continue;
        }
        let mut block = o;
        for _ in 0..objects.len() {
            if let Some(drive) = object(block, "Block", "Drive") {
                protected.insert(drive);
            }
            let Some(parent) = object(block, "Block", "CryptoBackingDevice")
                .or_else(|| object(block, "Partition", "Table"))
                .and_then(|path| objects.get(&path))
            else {
                break;
            };
            block = parent;
        }
    }
    protected
}

/// The kernel's sequence number of the disk behind `o`, new for every
/// connection.
fn disk_sequence(o: &Interfaces) -> Option<u64> {
    let links = prop(o, "Block", "Symlinks")
        .and_then(|v| <Vec<Vec<u8>>>::try_from(v.try_clone().ok()?).ok())?;
    links.iter().find_map(|link| {
        let link = byte_string(link);
        let name = link.strip_prefix("/dev/disk/by-diskseq/")?;
        name.split("-part").next()?.parse().ok()
    })
}

fn is_efi_system(o: &Interfaces) -> bool {
    matches!(
        text(o, "Partition", "Type").to_ascii_lowercase().as_str(),
        "c12a7328-f81f-11d2-ba4b-00a0c93ec93b" | "0xef"
    )
}

/// The partitions of a disk as the kernel knows them: its sequence number, and
/// each partition's number, start and size in bytes.
type KernelTable = (u64, std::collections::BTreeSet<(u32, u64, u64)>);
type Kernel<'a> = &'a dyn Fn(&Path, &[backup_mounts::Mount]) -> Option<KernelTable>;

/// Reads the partitions of the disk `device`; none on any error.
fn kernel_partitions(device: &Path, mounts: &[backup_mounts::Mount]) -> Option<KernelTable> {
    fn read<T: std::str::FromStr>(path: PathBuf) -> Option<T> {
        std::fs::read_to_string(path).ok()?.trim().parse().ok()
    }
    let disk = Path::new("/sys/class/block").join(device.file_name()?);
    let mut devices = std::collections::HashSet::new();
    let mut unused = |path: &Path| {
        devices.insert(read::<String>(path.join("dev"))?);
        std::fs::read_dir(path.join("holders"))
            .ok()?
            .next()
            .is_none()
            .then_some(())
    };
    let sequence: u64 = read(disk.join("diskseq"))?;
    unused(&disk)?;
    let mut partitions = std::collections::BTreeSet::new();
    for entry in std::fs::read_dir(&disk).ok()? {
        let entry = entry.ok()?;
        let path = entry.path();
        if entry.file_type().ok()?.is_dir() && path.join("partition").try_exists().ok()? {
            unused(&path)?;
            partitions.insert((
                read(path.join("partition"))?,
                read::<u64>(path.join("start"))?.checked_mul(512)?,
                read::<u64>(path.join("size"))?.checked_mul(512)?,
            ));
        }
    }
    backup_mounts::check(&devices, mounts)?;
    (read(disk.join("diskseq")) == Some(sequence)).then_some((sequence, partitions))
}

/// Everything on the disk `disk`, as UDisks2 reports it and before any
/// filtering.
struct Layout<'a> {
    disk: &'a Interfaces,
    /// The partitions in their order on the disk.
    partitions: Vec<(&'a OwnedObjectPath, &'a Interfaces)>,
    /// Names this connection of the drive and each partition on it.
    identity: String,
    mounts: Vec<backup_mounts::Mount>,
}

/// The layout of `disk`; none when it isn't known completely, when the kernel
/// knows other partitions, or when the disk belongs to the system, an array or
/// a mapped device.
fn layout<'a>(objects: &'a Objects, disk: &str, kernel: Kernel<'_>) -> Option<Layout<'a>> {
    let (path, block) = objects.iter().find(|(p, _)| p.as_str() == disk)?;
    let drive = object(block, "Block", "Drive")?;
    let d = objects.get(&drive)?;
    // Leave room for GPT and alignment in addition to the Btrfs minimum.
    if number(block, "Block", "Size") < 120_000_000
        || !has(block, "Block")
        || has(block, "Partition")
        || !is_usb_drive(d)
        || protected_drives(objects).contains(&drive)
        || !(flag(d, "Drive", "Removable") || flag(d, "Drive", "MediaRemovable"))
    {
        return None;
    }
    let mut partitions: Vec<_> = objects
        .iter()
        .filter(|(_, o)| {
            has(o, "Partition") && object(o, "Partition", "Table").as_ref() == Some(path)
        })
        .collect();
    if partitions
        .iter()
        .any(|(_, o)| object(o, "Block", "Drive").as_ref() != Some(&drive))
    {
        return None;
    }
    partitions.sort_by_key(|(p, o)| (number(o, "Partition", "Offset"), p.as_str()));
    let mut listed = prop(block, "PartitionTable", "Partitions")
        .and_then(|v| <Vec<OwnedObjectPath>>::try_from(v.try_clone().ok()?).ok())
        .unwrap_or_default();
    listed.sort_by_key(|p| partitions.iter().position(|(found, _)| *found == p));
    if !listed.iter().eq(partitions.iter().map(|(p, _)| *p)) {
        return None;
    }
    let sequence = disk_sequence(block)?;
    let known = partitions
        .iter()
        .map(|(_, o)| {
            let index = number32(o, "Partition", "Number")?;
            let offset = number(o, "Partition", "Offset");
            Some((index, offset, number(o, "Partition", "Size")))
        })
        .collect::<Option<_>>()?;
    let mounts =
        backup_mounts::collect(std::iter::once((path, block)).chain(partitions.iter().copied()))?;
    if kernel(&device(block)?, &mounts)? != (sequence, known) {
        return None;
    }
    let mut blocks = std::iter::once((path, block)).chain(partitions.iter().copied());
    if blocks.any(|(p, o)| {
        flag(o, "Block", "ReadOnly")
            || object(o, "Block", "MDRaidMember").is_some()
            || objects
                .values()
                .any(|other| object(other, "Block", "CryptoBackingDevice").as_ref() == Some(p))
    }) {
        return None;
    }
    let content = |o: &Interfaces| {
        format!(
            "{}:{}:{}",
            number(o, "Block", "Size"),
            text(o, "Block", "IdType"),
            text(o, "Block", "IdUUID")
        )
    };
    let mut identity = format!(
        "{drive}:{}:{}:{}:{}:{}",
        number(d, "Drive", "TimeDetected"),
        number(d, "Drive", "TimeMediaDetected"),
        sequence,
        text(block, "PartitionTable", "Type"),
        content(block)
    );
    for (_, o) in &partitions {
        identity.push_str(&format!(
            "|{}:{:?}:{}:{}:{}",
            number(o, "Partition", "Offset"),
            text(o, "Partition", "Name"),
            text(o, "Partition", "UUID"),
            text(o, "Partition", "Type"),
            content(o)
        ));
    }
    Some(Layout {
        disk: block,
        partitions,
        mounts,
        identity,
    })
}

pub(super) fn preparation_mounts(
    objects: &Objects,
    disk: &str,
) -> Option<Vec<(OwnedObjectPath, PathBuf)>> {
    Some(
        layout(objects, disk, &kernel_partitions)?
            .mounts
            .into_iter()
            .map(|m| (m.block, m.point))
            .collect(),
    )
}

impl Layout<'_> {
    /// Whether the drive holds nothing but ordinary volumes, and how many.
    fn ordinary_volumes(&self) -> Option<usize> {
        let ordinary = |o: &Interfaces| {
            text(o, "Block", "IdUsage") == "filesystem"
                && ORDINARY.contains(&text(o, "Block", "IdType").as_str())
        };
        if self.partitions.is_empty() {
            return (!has(self.disk, "PartitionTable") && ordinary(self.disk)).then_some(1);
        }
        if !text(self.disk, "Block", "IdUsage").is_empty() {
            return None;
        }
        let (efi, volumes): (Vec<_>, Vec<_>) =
            self.partitions.iter().partition(|(_, o)| is_efi_system(o));
        let small = |o: &Interfaces| {
            text(o, "Block", "IdType") == "vfat" && number(o, "Block", "Size") <= SMALL_EFI
        };
        (efi.len() <= 1
            && efi.iter().all(|(_, o)| small(o))
            && volumes.iter().all(|(_, o)| ordinary(o)))
        .then_some(volumes.len())
    }

    /// Whether the drive has no recognized contents, an empty GPT, or only an
    /// empty one that was made for backups.
    fn is_empty(&self) -> bool {
        let empty = |o: &Interfaces| {
            text(o, "Block", "IdUsage").is_empty() && text(o, "Block", "IdType").is_empty()
        };
        // A new disk or an interrupted GPT write can have no table. Require
        // explicit negative probe results, not just missing properties.
        if !has(self.disk, "PartitionTable") {
            return self.partitions.is_empty()
                && self.mounts.is_empty()
                && flag(self.disk, "Block", "HintPartitionable")
                && !flag(self.disk, "Block", "HintSystem")
                && !flag(self.disk, "Block", "HintIgnore")
                && ["Filesystem", "Swapspace", "Encrypted", "Partition", "Loop"]
                    .iter()
                    .all(|i| !has(self.disk, i))
                && ["IdType", "IdUsage", "IdLabel", "IdUUID", "IdVersion"]
                    .iter()
                    .all(|key| {
                        prop(self.disk, "Block", key).and_then(|v| v.downcast_ref::<&str>().ok())
                            == Some("")
                    });
        }
        text(self.disk, "PartitionTable", "Type") == "gpt"
            && empty(self.disk)
            && match self.partitions.as_slice() {
                [] => true,
                [(_, o)] => empty(o) && text(o, "Partition", "Name") == PARTITION,
                _ => false,
            }
    }
}

/// A USB drive that isn't optical or a memory card.
fn is_usb_drive(d: &Interfaces) -> bool {
    let media = text(d, "Drive", "Media");
    text(d, "Drive", "ConnectionBus") == "usb"
        && !flag(d, "Drive", "Optical")
        && !["flash_sd", "flash_ms", "flash_cf"]
            .iter()
            .any(|card| media.starts_with(card))
}

/// The USB drives without a volume that may be prepared for backups.
pub(super) fn empty_drives(objects: &Objects) -> Vec<Item> {
    empty_drives_on(objects, &kernel_partitions)
}

fn empty_drives_on(objects: &Objects, kernel: Kernel<'_>) -> Vec<Item> {
    let mut out = Vec::new();
    for (disk, block) in objects
        .iter()
        .filter(|(_, o)| has(o, "Block") && !has(o, "Partition"))
    {
        let Some(path) = object(block, "Block", "Drive") else {
            continue;
        };
        let Some(d) = objects.get(&path).filter(|d| is_usb_drive(d)) else {
            continue;
        };
        let disk = disk.as_str();
        let Some(layout) = layout(objects, disk, kernel).filter(Layout::is_empty) else {
            continue;
        };
        let size = number(layout.disk, "Block", "Size");
        let mut item = Item::new(
            format!("block:{}", disk.rsplit('/').next().unwrap_or_default()),
            Kind::Usb,
            "",
        );
        let model = format!(
            "{} {}",
            text(d, "Drive", "Vendor"),
            text(d, "Drive", "Model")
        );
        let serial = text(d, "Drive", "Serial");
        item.detail = format_size(size);
        for part in [model.trim(), serial.trim()] {
            if !part.is_empty() && !part.chars().any(char::is_control) {
                item.detail.push_str(&format!(" · {part}"));
            }
        }
        item.size = (size > 0).then_some(size);
        item.device = device(layout.disk);
        item.drive = Some(format!("drive:{}", basename(&path)));
        item.disk_sequence = disk_sequence(layout.disk);
        item.prepare_target = Some(layout.identity);
        out.push(item);
    }
    out
}

pub(super) fn bitlocker_message() -> String {
    "This drive is BitLocker-encrypted. Unlock it with its BitLocker password or recovery key."
        .into()
}

/// The items UDisks2 objects describe for user `uid`.
#[must_use]
pub fn items(objects: &Objects, uid: u32) -> Vec<Item> {
    items_on(objects, uid, &kernel_partitions)
}

fn items_on(objects: &Objects, uid: u32, kernel: Kernel<'_>) -> Vec<Item> {
    let mut out = Vec::new();
    let protected = protected_drives(objects);
    let mut drives_with_items = std::collections::HashSet::new();
    // Sorted, so identities and order never depend on hash iteration.
    let mut sorted: Vec<(&OwnedObjectPath, &Interfaces)> = objects.iter().collect();
    sorted.sort_by(|a, b| a.0.as_str().cmp(b.0.as_str()));
    for &(path, o) in &sorted {
        if !has(o, "Block")
            || flag(o, "Block", "HintIgnore")
            || object(o, "Block", "CryptoBackingDevice").is_some()
        {
            continue;
        }
        let fs_type = text(o, "Block", "IdType");
        let bitlocker = fs_type.eq_ignore_ascii_case("BitLocker");
        let encrypted = has(o, "Encrypted") || bitlocker;
        let cleartext = if encrypted {
            object(o, "Encrypted", "CleartextDevice").and_then(|p| objects.get(&p))
        } else {
            None
        };
        let fs_object = if encrypted { cleartext } else { Some(o) };
        let filesystem = fs_object.is_some_and(|f| has(f, "Filesystem"));
        if !filesystem && !encrypted && fs_type != "apfs" {
            continue;
        }
        if has(o, "Swapspace") || text(o, "Block", "IdType") == "swap" {
            continue;
        }
        let part_type = text(o, "Partition", "Type").to_ascii_lowercase();
        if HIDDEN_PARTITION_TYPES.contains(&part_type.as_str()) {
            continue;
        }
        let is_loop = has(o, "Loop");
        if is_loop && number32(o, "Loop", "SetupByUID") != Some(uid) {
            continue;
        }
        let drive_path = object(o, "Block", "Drive");
        let drive = drive_path.as_ref().and_then(|p| objects.get(p));
        let label_raw = {
            let own = text(o, "Block", "IdLabel");
            if own.is_empty() {
                cleartext
                    .map(|c| text(c, "Block", "IdLabel"))
                    .unwrap_or_default()
            } else {
                own
            }
        };
        if label_raw.to_ascii_uppercase().starts_with("ENZIMOS") {
            continue;
        }
        let points = fs_object.map(mount_points).unwrap_or_default();
        let removable = drive
            .is_some_and(|d| flag(d, "Drive", "Removable") || flag(d, "Drive", "MediaRemovable"));
        if !is_loop && points.iter().any(|p| !is_media_mount(p)) {
            continue;
        }
        let bus = drive
            .map(|d| text(d, "Drive", "ConnectionBus"))
            .unwrap_or_default();
        let media = drive.map(|d| text(d, "Drive", "Media")).unwrap_or_default();
        let optical = drive.is_some_and(|d| flag(d, "Drive", "Optical"));
        let kind = if is_loop {
            Kind::Image
        } else if optical {
            Kind::Optical
        } else if bus == "sdio"
            || media.starts_with("flash_sd")
            || media.starts_with("flash_ms")
            || media.starts_with("flash_cf")
        {
            Kind::Card
        } else if bus == "usb" || bus == "ieee1394" {
            Kind::Usb
        } else {
            Kind::Disk
        };
        let size = number(o, "Block", "Size");
        let label = if !label_raw.is_empty() {
            label_raw
        } else if is_loop {
            let raw = prop(o, "Loop", "BackingFile")
                .and_then(|v| <Vec<u8>>::try_from(v.try_clone().ok()?).ok())
                .unwrap_or_default();
            Path::new(&byte_string(&raw)).file_name().map_or_else(
                || crate::tr!("label-disk-image"),
                |n| n.to_string_lossy().into_owned(),
            )
        } else if size > 0 {
            crate::tr!("label-sized-volume", size = format_size(size))
        } else {
            crate::tr!("label-volume")
        };
        let model = drive
            .map(|d| {
                format!(
                    "{} {}",
                    text(d, "Drive", "Vendor"),
                    text(d, "Drive", "Model")
                )
                .trim()
                .to_owned()
            })
            .unwrap_or_default();
        let mut item = Item::new(block_id(path), kind, label);
        item.detail = match (size > 0, model.is_empty()) {
            (true, false) => format!("{} · {model}", format_size(size)),
            (true, true) => format_size(size),
            (false, _) => model,
        };
        let mount = points
            .iter()
            .find(|p| is_media_mount(p))
            .or_else(|| points.first())
            .cloned();
        item.state = if encrypted && cleartext.is_none() {
            State::Locked
        } else if mount.is_some() {
            State::Mounted
        } else {
            State::Unmounted
        };
        let apfs = fs_object.is_some_and(|f| text(f, "Block", "IdType") == "apfs");
        if apfs {
            item.label.push_str(" · APFS (read-only)");
        } else if bitlocker && cleartext.is_none() {
            item.label.push_str(" · BitLocker-encrypted");
            if !has(o, "Encrypted") {
                item.state = State::Failed {
                    reason: bitlocker_message(),
                };
            }
        }
        item.can_mount = mount.is_none() && filesystem && item.state != State::Locked;
        item.can_unmount = mount.is_some();
        item.mount_path = mount;
        item.read_only =
            apfs || flag(o, "Block", "ReadOnly") || matches!(fs_type.as_str(), "hfs" | "hfsplus");
        item.filesystem = (!fs_type.is_empty()).then_some(fs_type);
        // Only drives that can be unplugged are formatted from here; internal
        // disks belong to Settings, behind an administrator.
        let safe = drive_path.as_ref().is_some_and(|p| !protected.contains(p));
        item.can_format = safe && removable && !is_loop && !optical && !item.read_only;
        item.size = (size > 0).then_some(size);
        item.device = device(o);
        if let (Some(d), Some(dp)) = (drive, drive_path.as_ref()) {
            if item.can_format {
                let serial = text(d, "Drive", "Serial");
                if !serial.is_empty() && !serial.chars().any(char::is_control) {
                    item.detail.push_str(&format!(" · {serial}"));
                }
                item.format_target = Some(format!(
                    "{dp}:{}:{}:{size}:{}:{}",
                    number(d, "Drive", "TimeDetected"),
                    number(d, "Drive", "TimeMediaDetected"),
                    text(o, "Partition", "UUID"),
                    text(o, "Block", "IdUUID")
                ));
            }
            if is_usb_drive(d)
                && let Some(disk) = backup_disk(objects, &item.id)
            {
                item.disk_sequence = objects
                    .iter()
                    .find(|(p, _)| p.as_str() == disk)
                    .and_then(|(_, o)| disk_sequence(o));
                if item.can_format
                    && let Some(layout) = layout(objects, &disk, kernel)
                {
                    let volumes = layout.ordinary_volumes();
                    item.several_volumes = volumes.is_some_and(|count| count > 1);
                    item.prepare_target = (volumes == Some(1)).then_some(layout.identity);
                } else if item
                    .filesystem
                    .as_deref()
                    .is_some_and(|fs| ORDINARY.contains(&fs))
                {
                    item.prepare_in_use = true;
                }
            }
            item.can_eject = safe && flag(d, "Drive", "Ejectable");
            item.can_power_off = safe && flag(d, "Drive", "CanPowerOff") && removable;
            item.drive = Some(format!("drive:{}", basename(dp)));
            drives_with_items.insert(dp.clone());
        }
        out.push(item);
    }
    // Empty optical drives and card readers show "No media".
    for &(path, o) in &sorted {
        if !has(o, "Drive") || drives_with_items.contains(path) {
            continue;
        }
        let compat = prop(o, "Drive", "MediaCompatibility")
            .and_then(|v| <Vec<String>>::try_from(v.try_clone().ok()?).ok())
            .unwrap_or_default();
        let optical = compat.iter().any(|m| m.starts_with("optical"));
        let card = compat.iter().any(|m| m.starts_with("flash"));
        if !(optical || card) || flag(o, "Drive", "MediaAvailable") {
            continue;
        }
        let label = format!(
            "{} {}",
            text(o, "Drive", "Vendor"),
            text(o, "Drive", "Model")
        )
        .trim()
        .to_owned();
        let mut item = Item::new(
            format!("drive:{}", basename(path)),
            if optical { Kind::Optical } else { Kind::Card },
            if !label.is_empty() {
                label
            } else if optical {
                crate::tr!("label-optical-drive")
            } else {
                crate::tr!("label-card-reader")
            },
        );
        item.state = State::NoMedia;
        item.can_mount = false;
        // Without a tray, ejecting an empty reader does nothing.
        item.can_eject = optical && flag(o, "Drive", "Ejectable");
        item.drive = Some(format!("drive:{}", basename(path)));
        out.push(item);
    }
    out.sort_by(|a, b| (a.kind as u8, &a.label, &a.id).cmp(&(b.kind as u8, &b.label, &b.id)));
    out
}

/// A connection to UDisks2.
#[derive(Clone)]
pub struct Udisks {
    connection: zbus::Connection,
}

fn map_error(error: zbus::Error) -> Error {
    if let zbus::Error::MethodError(name, message, _) = &error {
        let message = message.clone().unwrap_or_default();
        let name = name.as_str();
        return if name.ends_with("DeviceBusy") {
            Error::Busy(crate::tr!("error-drive-busy"))
        } else if name.contains("NotAuthorized") {
            Error::NotAuthorized(crate::tr!("error-drive-not-allowed"))
        } else if name.ends_with("Cancelled") {
            Error::Failed(crate::tr!("error-cancelled"))
        } else if name.ends_with("ServiceUnknown") {
            Error::Unsupported(crate::tr!("error-udisks-missing"))
        } else if message.contains("passphrase")
            || message.contains("No key available")
            || message.contains("Operation not permitted")
        {
            Error::AuthFailed(crate::tr!("error-passphrase-refused"))
        } else {
            Error::Failed(message)
        };
    }
    Error::Failed(error.to_string())
}

impl Udisks {
    /// Use `connection` (the system bus).
    #[must_use]
    pub fn new(connection: zbus::Connection) -> Self {
        Self { connection }
    }

    /// All objects.
    ///
    /// # Errors
    /// When UDisks2 does not answer.
    pub async fn objects(&self) -> Result<Objects> {
        let proxy = zbus::fdo::ObjectManagerProxy::builder(&self.connection)
            .destination(UDISKS)
            .path(ROOT)
            .build()
            .await?;
        let objects = tokio::time::timeout(Duration::from_secs(25), proxy.get_managed_objects())
            .await
            .map_err(|_| Error::Timeout(crate::tr!("error-udisks-timeout")))?
            .map_err(|e| map_error(e.into()))?;
        Ok(objects
            .into_iter()
            .map(|(path, ifaces)| {
                let ifaces = ifaces
                    .into_iter()
                    .map(|(name, props)| (name.to_string(), props))
                    .collect();
                (path, ifaces)
            })
            .collect())
    }

    async fn call<B, R>(&self, path: &str, iface: &str, method: &str, body: &B) -> Result<R>
    where
        B: serde::Serialize + zbus::DynamicType,
        R: for<'d> serde::Deserialize<'d> + zbus::Type,
    {
        self.call_within(Some(ACTION_TIMEOUT), path, iface, method, body)
            .await
    }

    /// Without a `limit`, the call ends when UDisks2 answers.
    async fn call_within<B, R>(
        &self,
        limit: Option<Duration>,
        path: &str,
        iface: &str,
        method: &str,
        body: &B,
    ) -> Result<R>
    where
        B: serde::Serialize + zbus::DynamicType,
        R: for<'d> serde::Deserialize<'d> + zbus::Type,
    {
        let proxy = zbus::Proxy::new(
            &self.connection,
            UDISKS,
            path.to_owned(),
            format!("org.freedesktop.UDisks2.{iface}"),
        )
        .await?;
        let answer = proxy.call::<_, B, R>(method, body);
        match limit {
            Some(limit) => tokio::time::timeout(limit, answer)
                .await
                .map_err(|_| Error::Timeout(crate::tr!("error-drive-timeout")))?,
            None => answer.await,
        }
        .map_err(map_error)
    }

    fn options() -> HashMap<&'static str, Variant<'static>> {
        HashMap::from([("auth.no_user_interaction", Variant::from(false))])
    }

    async fn call_long<B, R>(&self, path: &str, iface: &str, method: &str, body: &B) -> Result<R>
    where
        B: serde::Serialize + zbus::DynamicType,
        R: for<'d> serde::Deserialize<'d> + zbus::Type,
    {
        self.call_within(Some(FORMAT_TIMEOUT), path, iface, method, body)
            .await
    }

    fn format_options(
        fs: &str,
        label: &str,
        passphrase: Option<&str>,
    ) -> HashMap<&'static str, Variant<'static>> {
        // No "tear-down": it also edits fstab/crypttab, which needs an
        // administrator; the caller closes what is open first.
        let mut options = Self::options();
        if let Some(secret) = passphrase {
            options.insert("encrypt.passphrase", Variant::from(secret.to_owned()));
            options.insert("encrypt.type", Variant::from("luks2"));
        }
        options.insert("update-partition-type", Variant::from(true));
        if !label.is_empty() {
            let label = if fs == "vfat" {
                label.to_ascii_uppercase()
            } else {
                label.to_owned()
            };
            options.insert("label", Variant::from(label));
        }
        if fs == "ext4" {
            // The new file system's top folder belongs to the user.
            options.insert("take-ownership", Variant::from(true));
        }
        options
    }

    pub(super) async fn format_objects(&self, id: &str, target: &str) -> Result<Objects> {
        let objects = self.objects().await?;
        if !items(&objects, rustix::process::getuid().as_raw())
            .iter()
            .any(|item| {
                item.id == id && item.can_format && item.format_target.as_deref() == Some(target)
            })
        {
            return Err(Error::Invalid(crate::tr!("error-not-formattable")));
        }
        Ok(objects)
    }

    /// Quick-format the block object `path` (a partition, or a drive
    /// without a partition table) as `fs`.
    ///
    /// # Errors
    /// UDisks2 refusals.
    pub async fn format_volume(
        &self,
        path: &str,
        fs: &str,
        label: &str,
        passphrase: Option<&str>,
    ) -> Result<()> {
        self.call_long::<_, ()>(
            path,
            "Block",
            "Format",
            &(fs, Self::format_options(fs, label, passphrase)),
        )
        .await
    }

    /// Erase the whole drive behind block object `disk`: a new MBR partition
    /// table (readable by cameras, TVs and older computers) with one
    /// partition formatted as `fs`. Returns the new partition's object path.
    ///
    /// # Errors
    /// UDisks2 refusals.
    pub async fn format_drive(
        &self,
        disk: &str,
        confirmed: &Objects,
        fs: &str,
        label: &str,
        passphrase: Option<&str>,
    ) -> Result<String> {
        let identity = |objects: &Objects| {
            let block = objects.iter().find(|(p, _)| p.as_str() == disk)?.1;
            let drive = object(block, "Block", "Drive")?;
            let d = objects.get(&drive)?;
            if protected_drives(objects).contains(&drive)
                || flag(block, "Block", "ReadOnly")
                || !(flag(d, "Drive", "Removable") || flag(d, "Drive", "MediaRemovable"))
            {
                return None;
            }
            Some((
                drive,
                number(d, "Drive", "TimeDetected"),
                number(d, "Drive", "TimeMediaDetected"),
            ))
        };
        let original = identity(confirmed)
            .ok_or_else(|| Error::Invalid(crate::tr!("error-not-formattable")))?;
        self.call_long::<_, ()>(disk, "Block", "Format", &("dos", Self::options()))
            .await?;
        if identity(&self.objects().await?) != Some(original) {
            return Err(Error::Invalid(crate::tr!("error-not-formattable")));
        }
        let kind = FORMATS
            .iter()
            .find(|(name, _)| *name == fs)
            .map_or("0x83", |(_, kind)| *kind);
        let created: OwnedObjectPath = self
            .call_long(
                disk,
                "PartitionTable",
                "CreatePartitionAndFormat",
                &(
                    1024u64 * 1024,
                    0u64,
                    kind,
                    "",
                    Self::options(),
                    fs,
                    Self::format_options(fs, label, passphrase),
                ),
            )
            .await?;
        Ok(created.to_string())
    }

    /// Erase the drive behind block object `disk` and give it one Btrfs
    /// volume for backups, which desktops don't mount by themselves. Returns
    /// the verified file system's UUID. `confirmed` is the
    /// state that was just checked.
    ///
    /// Nothing here waits for a password: the drive could be swapped for
    /// another one while the question is open.
    ///
    /// # Errors
    /// [`Error::Unfinished`] when erasure may have started but the drive is not ready, other
    /// failures mapped.
    pub(super) async fn prepare_drive(&self, disk: &str, confirmed: &Objects) -> Result<String> {
        let silent = || HashMap::from([("auth.no_user_interaction", Variant::from(true))]);
        let refused = || Error::Invalid(crate::tr!("error-not-formattable"));
        let connection = |objects: &Objects| {
            let block = objects.iter().find(|(p, _)| p.as_str() == disk)?.1;
            layout(objects, disk, &kernel_partitions).filter(|l| l.mounts.is_empty())?;
            let drive = object(block, "Block", "Drive")?;
            let d = objects.get(&drive)?;
            Some((
                number(d, "Drive", "TimeDetected"),
                number(d, "Drive", "TimeMediaDetected"),
                disk_sequence(block)?,
                drive,
            ))
        };
        let original = connection(confirmed).ok_or_else(refused)?;
        // UDisks can time out waiting for the new table after writing it.
        // A transport failure here tells us nothing about the old data.
        self.call_long::<_, ()>(disk, "Block", "Format", &("gpt", silent()))
            .await
            .map_err(|error| match error {
                Error::Failed(_) | Error::Timeout(_) => {
                    crate::log!(warn, "preparing {disk} interrupted: {}", error.message());
                    Error::Unfinished(crate::tr!("error-prepare-interrupted"))
                }
                other => other,
            })?;
        // The new partition's UUID and its file system's type and UUID, as long as
        // it is on the same drive.
        let find = async |created: &OwnedObjectPath| -> Result<(String, String, String)> {
            let objects = self.objects().await?;
            objects
                .get(created)
                .filter(|o| {
                    connection(&objects).as_ref() == Some(&original)
                        && object(o, "Partition", "Table").is_some_and(|t| t.as_str() == disk)
                })
                .map(|o| {
                    (
                        text(o, "Partition", "UUID"),
                        text(o, "Block", "IdType"),
                        text(o, "Block", "IdUUID"),
                    )
                })
                .ok_or_else(refused)
        };
        let finish = async {
            if connection(&self.objects().await?).as_ref() != Some(&original) {
                return Err(refused());
            }
            let created: OwnedObjectPath = self
                .call_long(
                    disk,
                    "PartitionTable",
                    "CreatePartition",
                    &(1024u64 * 1024, 0u64, LINUX_DATA, PARTITION, silent()),
                )
                .await?;
            let (partition, ..) = find(&created).await?;
            // Before there is a file system, so nothing can mount it first.
            self.call::<_, ()>(
                created.as_str(),
                "Partition",
                "SetFlags",
                &(NO_AUTOMOUNT, silent()),
            )
            .await?;
            if find(&created).await?.0 != partition {
                return Err(refused());
            }
            let mut options = silent();
            options.insert("label", Variant::from(BACKUPS));
            self.call_long::<_, ()>(created.as_str(), "Block", "Format", &("btrfs", options))
                .await?;
            for _ in 0..25 {
                if let Ok((found, kind, uuid)) = find(&created).await
                    && found == partition
                    && kind == "btrfs"
                    && !uuid.is_empty()
                {
                    return Ok(uuid);
                }
                tokio::time::sleep(Duration::from_millis(200)).await;
            }
            Err(refused())
        };
        finish.await.map_err(|error: Error| {
            crate::log!(warn, "preparing {disk} stopped: {}", error.message());
            Error::Unfinished(crate::tr!("error-prepare-unfinished"))
        })
    }

    pub(super) async fn has_filesystem(&self, path: &str) -> Result<bool> {
        self.objects()
            .await?
            .iter()
            .find(|(p, _)| p.as_str() == path)
            .map(|(_, o)| has(o, "Filesystem"))
            .ok_or_else(|| Error::NotFound(crate::tr!("error-drive-gone")))
    }

    /// Mount the file system at block object `path`.
    ///
    /// # Errors
    /// UDisks2 failures, mapped.
    pub async fn mount(&self, path: &str) -> Result<PathBuf> {
        let objects = self.objects().await?;
        let mut options = Self::options();
        let block = objects
            .iter()
            .find(|(p, _)| p.as_str() == path)
            .ok_or_else(|| Error::NotFound(crate::tr!("error-drive-gone")))?
            .1;
        let clear = object(block, "Encrypted", "CleartextDevice");
        let (path, block) = if let Some(clear) = &clear {
            (
                clear.as_str(),
                objects
                    .get(clear)
                    .ok_or_else(|| Error::NotFound(crate::tr!("error-drive-gone")))?,
            )
        } else {
            (path, block)
        };
        let kind = text(block, "Block", "IdType");
        if kind.eq_ignore_ascii_case("BitLocker") {
            return Err(Error::Invalid(bitlocker_message()));
        }
        if matches!(kind.as_str(), "hfs" | "hfsplus" | "apfs") {
            options.insert("options", Variant::from("ro"));
        }
        match self
            .call::<_, String>(path, "Filesystem", "Mount", &(options,))
            .await
        {
            Ok(point) => Ok(PathBuf::from(point)),
            Err(Error::Failed(message)) if message.contains("already mounted") => {
                let objects = self.objects().await?;
                let o = objects
                    .iter()
                    .find(|(p, _)| p.as_str() == path)
                    .map(|(_, o)| o);
                o.and_then(|o| mount_points(o).into_iter().next())
                    .ok_or(Error::Failed(message))
            }
            Err(error) => Err(error),
        }
    }

    /// Unmount the file system at block object `path`.
    ///
    /// # Errors
    /// UDisks2 failures, mapped.
    pub async fn unmount(&self, path: &str, force: bool) -> Result<()> {
        let mut options = Self::options();
        options.insert("force", Variant::from(force));
        self.unmount_with(path, options).await
    }

    /// Unmount the file system at `path` without force and without asking for
    /// a password.
    pub(super) async fn unmount_silently(&self, path: &str) -> Result<()> {
        let silent = HashMap::from([("auth.no_user_interaction", Variant::from(true))]);
        self.unmount_with(path, silent).await
    }

    async fn unmount_with(&self, path: &str, options: HashMap<&str, Variant<'_>>) -> Result<()> {
        match self
            .call_within::<_, ()>(None, path, "Filesystem", "Unmount", &(options,))
            .await
        {
            Err(Error::Failed(message)) if message.contains("not mounted") => Ok(()),
            other => other,
        }
    }

    pub(super) async fn encrypted_identity(&self, path: &str) -> Result<String> {
        let objects = self.objects().await?;
        let missing = || Error::Invalid(crate::tr!("error-drive-gone"));
        let block = objects
            .iter()
            .find(|(p, _)| p.as_str() == path)
            .ok_or_else(missing)?
            .1;
        let uuid = text(block, "Block", "IdUUID");
        if !has(block, "Encrypted")
            || uuid.is_empty()
            || !uuid.bytes().all(|b| b.is_ascii_hexdigit() || b == b'-')
        {
            return Err(missing());
        }
        let drive = object(block, "Block", "Drive").ok_or_else(missing)?;
        Ok(format!("{drive}:{uuid}"))
    }

    /// Unlock the encrypted block `path`; returns the cleartext object path.
    ///
    /// # Errors
    /// [`Error::AuthFailed`] for a wrong passphrase, other failures mapped.
    pub async fn unlock(&self, path: &str, passphrase: &crate::secret::Secret) -> Result<String> {
        let text = passphrase.as_text().map_err(Error::Invalid)?.to_owned();
        let text = zeroize::Zeroizing::new(text);
        let cleartext: OwnedObjectPath = self
            .call(
                path,
                "Encrypted",
                "Unlock",
                &(text.as_str(), Self::options()),
            )
            .await?;
        Ok(cleartext.to_string())
    }

    /// Lock the encrypted block `path`.
    ///
    /// # Errors
    /// UDisks2 failures, mapped.
    pub async fn lock(&self, path: &str) -> Result<()> {
        self.call_within::<_, ()>(None, path, "Encrypted", "Lock", &(Self::options(),))
            .await
    }

    /// Eject the drive `path`.
    ///
    /// # Errors
    /// UDisks2 failures, mapped.
    pub async fn eject(&self, path: &str) -> Result<()> {
        self.call_within::<_, ()>(None, path, "Drive", "Eject", &(Self::options(),))
            .await
    }

    /// Power off the drive `path`.
    ///
    /// # Errors
    /// UDisks2 failures, mapped.
    pub async fn power_off(&self, path: &str) -> Result<()> {
        self.call_within::<_, ()>(None, path, "Drive", "PowerOff", &(Self::options(),))
            .await
    }

    /// Attach a disk image read-only; returns the loop block object path.
    ///
    /// # Errors
    /// UDisks2 failures, mapped.
    pub async fn loop_setup(&self, image: std::os::fd::OwnedFd) -> Result<String> {
        let mut options = Self::options();
        options.insert("read-only", Variant::from(true));
        let fd = zbus::Fd::from(image);
        let block: OwnedObjectPath = self
            .call(
                &format!("{ROOT}/Manager"),
                "Manager",
                "LoopSetup",
                &(fd, options),
            )
            .await?;
        Ok(block.to_string())
    }

    /// Detach a loop device.
    ///
    /// # Errors
    /// UDisks2 failures, mapped.
    pub async fn loop_delete(&self, path: &str) -> Result<()> {
        self.call::<_, ()>(path, "Loop", "Delete", &(Self::options(),))
            .await
    }

    /// Wait for any UDisks2 signal, yielding after each burst.
    ///
    /// # Errors
    /// When the signal subscription fails.
    pub async fn changes(&self) -> Result<impl futures_util::Stream<Item = ()> + use<>> {
        let rule = zbus::MatchRule::builder()
            .msg_type(zbus::message::Type::Signal)
            .path_namespace(ROOT)
            .build()?;
        let stream = zbus::MessageStream::for_match_rule(
            rule,
            &self.connection,
            std::num::NonZeroUsize::new(256),
        )
        .await?;
        let owner = zbus::MatchRule::builder()
            .msg_type(zbus::message::Type::Signal)
            .interface("org.freedesktop.DBus")
            .member("NameOwnerChanged")
            .arg(0, UDISKS)
            .build()?;
        let owner_stream = zbus::MessageStream::for_match_rule(
            owner,
            &self.connection,
            std::num::NonZeroUsize::new(16),
        )
        .await?;
        Ok(futures_util::stream::select(stream, owner_stream).map(|_| ()))
    }
}

/// UDisks can group sticks with a repeated serial under one Drive.
/// Follow the selected partition to its own table, never a sibling disk.
pub(super) fn backup_disk(objects: &Objects, id: &str) -> Option<String> {
    let path = object_path(id)?;
    let (_, block) = objects.iter().find(|(p, _)| p.as_str() == path)?;
    if has(block, "Partition") {
        let table = object(block, "Partition", "Table")?;
        (object(objects.get(&table)?, "Block", "Drive")? == object(block, "Block", "Drive")?)
            .then(|| table.to_string())
    } else {
        Some(path)
    }
}

/// The block object of the whole disk behind drive object `drive` (the one
/// that is not a partition).
#[must_use]
pub fn whole_disk(objects: &Objects, drive: &str) -> Option<String> {
    let found: Vec<&OwnedObjectPath> = objects
        .iter()
        .filter(|(_, o)| {
            has(o, "Block")
                && !has(o, "Partition")
                && object(o, "Block", "Drive").is_some_and(|d| d.as_str() == drive)
        })
        .map(|(path, _)| path)
        .collect();

    if found.len() != 1 {
        return None;
    }
    found.first().map(ToString::to_string)
}

/// Object path of an item identity (`block:sdb1` or `drive:Name`).
#[must_use]
pub fn object_path(id: &str) -> Option<String> {
    if let Some(name) = id.strip_prefix("block:") {
        return (!name.contains('/')).then(|| format!("{ROOT}/block_devices/{name}"));
    }
    id.strip_prefix("drive:")
        .filter(|n| !n.contains('/'))
        .map(|name| format!("{ROOT}/drives/{name}"))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn obj(entries: &[(&str, &[(&str, Variant<'_>)])]) -> Interfaces {
        entries
            .iter()
            .map(|(iface, props)| {
                (
                    format!("org.freedesktop.UDisks2.{iface}"),
                    props
                        .iter()
                        .map(|(k, v)| {
                            (
                                (*k).to_owned(),
                                OwnedVariant::try_from(v.try_clone().unwrap()).unwrap(),
                            )
                        })
                        .collect(),
                )
            })
            .collect()
    }

    fn path(p: &str) -> OwnedObjectPath {
        OwnedObjectPath::try_from(p).unwrap()
    }

    fn points(list: &[&str]) -> Variant<'static> {
        Variant::from(
            list.iter()
                .map(|p| {
                    let mut b = p.as_bytes().to_vec();
                    b.push(0);
                    b
                })
                .collect::<Vec<_>>(),
        )
    }

    #[test]
    fn drives_are_presented_and_system_volumes_hidden() {
        let usb_drive = path("/org/freedesktop/UDisks2/drives/Stick");
        let sys_drive = path("/org/freedesktop/UDisks2/drives/Internal");
        let mut objects: Objects = HashMap::new();
        objects.insert(
            usb_drive.clone(),
            obj(&[(
                "Drive",
                &[
                    ("ConnectionBus", Variant::from("usb")),
                    ("Removable", Variant::from(true)),
                    ("CanPowerOff", Variant::from(true)),
                    ("Vendor", Variant::from("ACME")),
                    ("Model", Variant::from("Stick")),
                ],
            )]),
        );
        objects.insert(
            sys_drive.clone(),
            obj(&[(
                "Drive",
                &[
                    ("ConnectionBus", Variant::from("")),
                    ("Removable", Variant::from(false)),
                ],
            )]),
        );
        let block = |drive: &OwnedObjectPath,
                     label: &str,
                     mounts: &[&str],
                     extra: &[(&str, &[(&str, Variant<'static>)])]| {
            let mut o = obj(&[
                (
                    "Block",
                    &[
                        ("Drive", Variant::from(drive.clone())),
                        ("IdLabel", Variant::from(label.to_owned())),
                        ("Size", Variant::from(16_000_000_000u64)),
                        ("CryptoBackingDevice", Variant::from(path("/"))),
                    ],
                ),
                ("Filesystem", &[("MountPoints", points(mounts))]),
            ]);
            o.extend(obj(extra));
            o
        };
        objects.insert(
            path("/org/freedesktop/UDisks2/block_devices/sdb1"),
            block(&usb_drive, "PHOTOS", &["/run/media/alice/PHOTOS"], &[]),
        );
        objects.insert(
            path("/org/freedesktop/UDisks2/block_devices/sda2"),
            block(&sys_drive, "", &["/"], &[]),
        );
        objects.insert(
            path("/org/freedesktop/UDisks2/block_devices/sda3"),
            block(&sys_drive, "Windows", &[], &[]),
        );
        objects.insert(
            path("/org/freedesktop/UDisks2/block_devices/sda1"),
            block(
                &sys_drive,
                "",
                &[],
                &[(
                    "Partition",
                    &[(
                        "Type",
                        Variant::from("C12A7328-F81F-11D2-BA4B-00A0C93EC93B"),
                    )],
                )],
            ),
        );
        objects.insert(
            path("/org/freedesktop/UDisks2/block_devices/sda4"),
            block(&sys_drive, "ENZIMOS_ROOT", &[], &[]),
        );
        let mut locked = obj(&[
            (
                "Block",
                &[
                    ("Drive", Variant::from(usb_drive)),
                    ("Size", Variant::from(1_000u64)),
                    ("CryptoBackingDevice", Variant::from(path("/"))),
                ],
            ),
            (
                "Encrypted",
                &[("CleartextDevice", Variant::from(path("/")))],
            ),
        ]);
        locked.extend(obj(&[("Partition", &[("Type", Variant::from("0x83"))])]));
        objects.insert(path("/org/freedesktop/UDisks2/block_devices/sdb2"), locked);

        let items = items(&objects, 1000);
        let before = items.iter().find(|v| v.id == "block:sdb1").unwrap();
        assert!(before.can_format && before.format_target.is_some());
        let drive = path("/org/freedesktop/UDisks2/drives/Stick");
        objects
            .get_mut(&drive)
            .unwrap()
            .get_mut("org.freedesktop.UDisks2.Drive")
            .unwrap()
            .insert("TimeDetected".into(), OwnedVariant::from(42u64));
        let replaced = super::items(&objects, 1000);
        assert_ne!(
            before.format_target,
            replaced
                .iter()
                .find(|v| v.id == "block:sdb1")
                .unwrap()
                .format_target
        );
        objects.insert(
            path("/clear"),
            obj(&[
                (
                    "Block",
                    &[(
                        "CryptoBackingDevice",
                        Variant::from(path("/org/freedesktop/UDisks2/block_devices/sdb2")),
                    )],
                ),
                ("Filesystem", &[("MountPoints", points(&["/"]))]),
            ]),
        );
        let boot = super::items(&objects, 1000);
        let sibling = boot.iter().find(|v| v.id == "block:sdb1").unwrap();
        assert!(!sibling.can_format && !sibling.can_power_off && sibling.format_target.is_none());
        let ids: Vec<&str> = items.iter().map(|i| i.id.as_str()).collect();
        assert!(
            !ids.contains(&"block:sda2"),
            "the root file system is never offered"
        );
        assert!(!ids.contains(&"block:sda1"), "EFI system partition hidden");
        assert!(!ids.contains(&"block:sda4"), "enzimOS's own volumes hidden");
        let windows = items
            .iter()
            .find(|i| i.id == "block:sda3")
            .expect("unmounted internal volume offered");
        assert_eq!(
            (windows.kind, windows.can_power_off),
            (Kind::Disk, false),
            "internal disk"
        );
        let usb = items
            .iter()
            .find(|i| i.id == "block:sdb1")
            .expect("USB volume");
        assert_eq!(
            (
                usb.kind,
                &usb.state,
                usb.mount_path.as_deref(),
                usb.can_power_off,
                usb.drive.as_deref()
            ),
            (
                Kind::Usb,
                &State::Mounted,
                Some(Path::new("/run/media/alice/PHOTOS")),
                true,
                Some("drive:Stick")
            ),
            "mounted USB stick"
        );
        let crypt = items
            .iter()
            .find(|i| i.id == "block:sdb2")
            .expect("locked volume");
        assert_eq!(
            (&crypt.state, crypt.can_mount),
            (&State::Locked, false),
            "locked volumes need Unlock"
        );
        assert_eq!(
            object_path("block:sdb1").as_deref(),
            Some("/org/freedesktop/UDisks2/block_devices/sdb1"),
            "id maps back"
        );
        assert_eq!(object_path("block:../x"), None, "ids cannot escape");
    }

    #[test]
    fn an_empty_card_reader_is_listed() {
        let objects = HashMap::from([(
            path("/org/freedesktop/UDisks2/drives/Reader"),
            obj(&[(
                "Drive",
                &[
                    ("MediaCompatibility", Variant::from(vec!["flash_sd"])),
                    ("MediaAvailable", Variant::from(false)),
                    ("Ejectable", Variant::from(true)),
                ],
            )]),
        )]);
        let items = items(&objects, 1000);
        assert_eq!(items.len(), 1);
        assert_eq!(
            (items[0].kind, &items[0].state),
            (Kind::Card, &State::NoMedia)
        );
        assert!(!items[0].can_mount && !items[0].can_eject);
    }

    #[test]
    fn only_a_drive_with_one_ordinary_volume_is_erased_for_backups() {
        const EFI: &str = "c12a7328-f81f-11d2-ba4b-00a0c93ec93b";
        let block = |n: usize| path(&format!("{ROOT}/block_devices/sdb{n}"));
        let disk = path(&format!("{ROOT}/block_devices/sdb"));
        let drive = path(&format!("{ROOT}/drives/Stick"));
        // Each partition: type, usage, file system, size.
        let stick = |parts: &[(&str, &str, &str, u64)]| -> Objects {
            let common = |size: u64, usage: &str, fs: &str| {
                vec![
                    ("Device", Variant::from(b"/dev/sdb\0".to_vec())),
                    ("Drive", Variant::from(drive.clone())),
                    ("Size", Variant::from(size)),
                    ("IdUsage", Variant::from(usage.to_owned())),
                    ("IdType", Variant::from(fs.to_owned())),
                    ("IdUUID", Variant::from(format!("fs-{fs}"))),
                    ("Symlinks", points(&["/dev/disk/by-diskseq/7"])),
                ]
            };
            let table: Vec<OwnedObjectPath> = (1..=parts.len()).map(block).collect();
            let mut objects = Objects::from([
                (
                    drive.clone(),
                    obj(&[(
                        "Drive",
                        &[
                            ("ConnectionBus", Variant::from("usb")),
                            ("Removable", Variant::from(true)),
                        ],
                    )]),
                ),
                (
                    disk.clone(),
                    obj(&[
                        ("Block", &common(8 << 30, "", "")),
                        (
                            "PartitionTable",
                            &[
                                ("Type", Variant::from("gpt")),
                                ("Partitions", Variant::from(table)),
                            ],
                        ),
                    ]),
                ),
            ]);
            for (index, (kind, usage, fs, size)) in parts.iter().enumerate() {
                let mut o = obj(&[
                    ("Block", &common(*size, usage, fs)),
                    (
                        "Partition",
                        &[
                            ("Table", Variant::from(disk.clone())),
                            ("Type", Variant::from((*kind).to_owned())),
                            ("Number", Variant::from(index as u32 + 1)),
                            ("Offset", Variant::from((index as u64 + 1) << 20)),
                            ("Size", Variant::from(*size)),
                            ("Name", Variant::from("enzimOS Backups")),
                        ],
                    ),
                ]);
                if *usage == "filesystem" {
                    o.extend(obj(&[("Filesystem", &[("MountPoints", points(&[]))])]));
                }
                objects.insert(block(index + 1), o);
            }
            objects
        };
        // The kernel knows partitions of these sizes.
        let kernel = |sizes: &[u64]| -> KernelTable {
            let partition = |(i, size): (usize, &u64)| (i as u32 + 1, (i as u64 + 1) << 20, *size);
            (7, sizes.iter().enumerate().map(partition).collect())
        };
        let read = |objects: &Objects, sizes: &[u64]| {
            let items = items_on(objects, 1000, &|_, _| Some(kernel(sizes)));
            let first = items.into_iter().find(|i| i.id == "block:sdb1").unwrap();
            assert!(first.can_format);
            (first.prepare_target, first.several_volumes)
        };
        let target = |objects: &Objects| {
            let mut sizes: Vec<(u64, u64)> = objects
                .values()
                .filter(|o| has(o, "Partition"))
                .map(|o| {
                    (
                        number(o, "Partition", "Offset"),
                        number(o, "Partition", "Size"),
                    )
                })
                .collect();
            sizes.sort_unstable();
            read(
                objects,
                &sizes.iter().map(|(_, size)| *size).collect::<Vec<_>>(),
            )
        };
        let photos = ("0x07", "filesystem", "exfat", 4 << 30);
        let (one, several) = target(&stick(&[photos]));
        assert!(one.is_some() && !several);
        let mut mounted = stick(&[photos]);
        mounted
            .get_mut(&block(1))
            .unwrap()
            .get_mut("org.freedesktop.UDisks2.Filesystem")
            .unwrap()
            .insert(
                "MountPoints".into(),
                OwnedVariant::try_from(points(&["/run/media/user/photos"])).unwrap(),
            );
        assert_eq!(target(&mounted).0, None);
        let mut tiny = stick(&[("0x0c", "filesystem", "vfat", 32 << 20)]);
        tiny.get_mut(&disk)
            .unwrap()
            .get_mut("org.freedesktop.UDisks2.Block")
            .unwrap()
            .insert("Size".into(), OwnedVariant::from(64u64 << 20));
        assert_eq!(target(&tiny).0, None);
        assert!(
            target(&stick(&[photos, (EFI, "filesystem", "vfat", 200 << 20)]))
                .0
                .is_some()
        );

        let second = |usage, fs| target(&stick(&[photos, ("0x83", usage, fs, 1 << 30)]));
        assert_eq!(second("filesystem", "ext4"), (None, true));
        for (usage, fs) in [
            ("filesystem", "btrfs"),
            ("crypto", "crypto_LUKS"),
            ("raid", "isw_raid_member"),
            ("other", "swap"),
            ("", ""),
        ] {
            assert_eq!(second(usage, fs), (None, false), "{fs}");
        }
        // A partition that is reported by the table alone, or by itself alone.
        let mut incomplete = stick(&[photos, photos]);
        incomplete.remove(&block(2));
        assert_eq!(target(&incomplete), (None, false));
        let mut incomplete = stick(&[photos, photos]);
        let alone = stick(&[photos]).remove(&disk).unwrap();
        incomplete.insert(disk.clone(), alone);
        assert_eq!(target(&incomplete), (None, false));

        // One that only the kernel knows.
        assert_eq!(read(&stick(&[photos]), &[4 << 30, 1 << 30]), (None, false));

        // No known contents, an empty table or our own empty partition.
        let empty = |objects: &Objects, sizes: &[u64]| {
            empty_drives_on(objects, &|_, _| Some(kernel(sizes))).len()
        };
        let ours = stick(&[(LINUX_DATA, "", "", 4 << 30)]);
        assert_eq!(empty(&stick(&[]), &[]), 1);
        let mut raw = stick(&[]);
        let whole = raw.get_mut(&disk).unwrap();
        whole.remove("org.freedesktop.UDisks2.PartitionTable");
        let props = whole.get_mut("org.freedesktop.UDisks2.Block").unwrap();
        props.insert("HintPartitionable".into(), true.into());
        for key in ["IdUUID", "IdLabel", "IdVersion"] {
            props.insert(
                key.into(),
                OwnedVariant::try_from(Variant::from("")).unwrap(),
            );
        }
        assert_eq!(empty(&raw, &[]), 1);
        assert_eq!(empty(&raw, &[4 << 30]), 0);
        assert_eq!(empty(&ours, &[4 << 30]), 1);
        assert_eq!(empty(&stick(&[]), &[4 << 30]), 0);
        assert_eq!(empty(&stick(&[photos]), &[4 << 30]), 0);
        let mut other = ours;
        other
            .get_mut(&block(1))
            .and_then(|o| o.get_mut("org.freedesktop.UDisks2.Partition"))
            .unwrap()
            .remove("Name");
        assert_eq!(empty(&other, &[4 << 30]), 0);

        let mut changed = stick(&[photos]);
        let partition = changed.get_mut(&block(1)).unwrap();
        partition
            .get_mut("org.freedesktop.UDisks2.Partition")
            .unwrap()
            .insert(
                "Type".into(),
                OwnedVariant::try_from(Variant::from("0x0c")).unwrap(),
            );
        assert_ne!(target(&changed).0, one);
    }
}
