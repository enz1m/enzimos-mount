//! Only the session's ordinary UDisks mounts can be released for preparation.

use super::{Interfaces, OwnedObjectPath, Path, PathBuf, Variant, mount_points, number, prop};
use std::collections::{HashMap, HashSet};
use std::os::unix::ffi::OsStrExt;

pub(super) struct Mount {
    pub block: OwnedObjectPath,
    pub point: PathBuf,
    dev: String,
}

pub(super) fn collect<'a>(
    blocks: impl Iterator<Item = (&'a OwnedObjectPath, &'a Interfaces)>,
) -> Option<Vec<Mount>> {
    let mut mounts = Vec::new();
    for (block, o) in blocks {
        let points = mount_points(o);
        if points.is_empty() {
            continue;
        }
        let [point] = points.as_slice() else {
            return None;
        };
        let user = nix::unistd::User::from_uid(nix::unistd::Uid::current()).ok()??;
        let options = Vec::<String>::try_from(
            prop(o, "Block", "UserspaceMountOptions")?
                .try_clone()
                .ok()?,
        )
        .ok()?;
        if point.parent()? != Path::new("/run/media").join(user.name)
            || !options.iter().any(|v| v == "uhelper=udisks2")
            || !matches!(&**prop(o,"Block","Configuration")?, Variant::Array(a) if a.is_empty())
        {
            return None;
        }
        let dev = number(o, "Block", "DeviceNumber");
        mounts.push(Mount {
            block: block.clone(),
            point: point.clone(),
            dev: format!("{}:{}", rustix::fs::major(dev), rustix::fs::minor(dev)),
        });
    }
    Some(mounts)
}

// A private service can inherit the same shared mount. Such a replica
// disappears with the original. An independent mount or bind must block.
pub(super) fn check(devices: &HashSet<String>, allowed: &[Mount]) -> Option<()> {
    let mut shared = HashMap::new();
    let mut seen = HashSet::new();
    let mut inspect = |table: &str, local: bool| {
        let mut found = HashSet::new();
        for row in table.lines() {
            let mut fields = row.split_ascii_whitespace().skip(2);
            let dev = fields.next()?;
            if !devices.contains(dev) {
                continue;
            }
            let mount = allowed.iter().find(|m| m.dev == dev)?;
            if !found.insert(dev)
                || fields.next()? != "/"
                || crate::mountinfo::unescape(fields.next()?.as_bytes())
                    != mount.point.as_os_str().as_bytes()
            {
                return None;
            }
            let tags = fields.skip(1).take_while(|v| *v != "-");
            if local {
                if let Some(group) = tags.into_iter().find_map(|s| s.strip_prefix("shared:")) {
                    shared.insert(mount.dev.as_str(), group.to_owned());
                }
            } else {
                let group = shared.get(dev)?.as_str();
                if !tags.into_iter().any(|v| {
                    v.strip_prefix("shared:")
                        .or_else(|| v.strip_prefix("master:"))
                        == Some(group)
                }) {
                    return None;
                }
            }
        }
        (!local || found.len() == allowed.len()).then_some(())
    };
    seen.insert(std::fs::read_link("/proc/self/ns/mnt").ok()?);
    inspect(&std::fs::read_to_string("/proc/self/mountinfo").ok()?, true)?;
    for proc in std::fs::read_dir("/proc").ok()?.flatten() {
        if proc.file_name().as_bytes()[0].is_ascii_digit()
            && let Ok(ns) = std::fs::read_link(proc.path().join("ns/mnt"))
            && !seen.contains(&ns)
            && let Ok(table) = std::fs::read_to_string(proc.path().join("mountinfo"))
        {
            inspect(&table, false)?;
            seen.insert(ns);
        }
    }
    Some(())
}
