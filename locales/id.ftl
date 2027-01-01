# enzimos-mount: messages shown to people (errors, item names, notifications).
# Other catalogs fall back to en-US for missing messages.

## Item names and details

label-folder-on-host = { $folder } pada { $host }
label-protocol-on-host = { $protocol } pada { $host }
label-phone = Telepon
label-camera = Kamera
label-ios-detail = iPhone atau iPad
label-volume = Volume
label-sized-volume = { $size } Volume
label-disk-image = Gambar Disk
label-optical-drive = Penggerak Optik
label-card-reader = Pembaca Kartu
size-bytes = { $count ->
    [one]{ $count } byte
   *[other]{ $count } byte
}
number-decimal-separator = { "." }
keyring-item-title = Lokasi jaringan “{ $label }”
feature-phones = Dukungan telepon
feature-share-browsing = Bagikan penjelajahan

feature-sftp = SFTP dukungan
feature-webdav-ftp = dukungan WebDAV dan FTP
## Notifications

notify-app-name = Perangkat
notify-connected = { $device } terhubung
notify-connected-phone = Buka kuncinya dan pilih “Transfer file” di pengaturan USB untuk melihat filenya.
notify-connected-ios = Buka kuncinya dan ketuk “Percaya” jika diminta, lalu buka untuk melihat fotonya.
notify-connected-camera = Buka untuk melihat fotonya.
notify-disconnected = { $device } terputus
notify-disconnected-body = Koneksi berakhir secara tidak terduga. File di dalamnya tidak lagi tersedia.
notify-attention = { $device } membutuhkan perhatian Anda
notify-attention-sign-in = Buka di File untuk masuk.
notify-attention-identity = Buka di File untuk memeriksa identitas server.
notify-open-failed = { $device } tidak dapat dibuka
notify-trust = Percayai komputer ini di { $device }
notify-trust-body = Buka kunci iPhone dan ketuk “Percaya”. Foto-fotonya terbuka segera setelah Anda melakukannya.
notify-unplug = { $device } dapat dicabut
notify-unplug-body = Filenya ditutup.
notify-not-responding = { $device } tidak merespons
notify-not-responding-body = File di dalamnya tidak dapat dibuka sampai dijawab lagi. Anda dapat memutuskan sambungannya.
notify-auto-failed = { $device } tidak terhubung
notify-auto-password = Ini memerlukan kata sandi Anda sebelum dapat terhubung secara otomatis. Buka di File untuk masuk.
notify-auto-identity = Identitas server harus dikonfirmasi. Buka di File untuk memeriksanya.
action-open = Buka
action-reconnect = Hubungkan kembali
action-try-again = Coba Lagi
action-disconnect = Putuskan

## Addresses

uri-control-characters = Alamat berisi karakter kontrol
uri-empty = Masukkan alamat server
uri-too-long = Alamatnya terlalu panjang
uri-not-valid = Alamatnya tidak valid
uri-scheme = Gunakan smb://, sftp://, nfs://, dav://, davs://, ftp:// atau ftps://
uri-password = Jangan memasukkan kata sandi di alamat tersebut; kamu akan diminta untuk itu
uri-query = Alamatnya mungkin tidak berisi ? atau #
uri-no-host = Alamat tersebut tidak memiliki nama server
uri-bad-host = Nama server tidak valid
uri-bad-user = Nama pengguna tidak valid
uri-bad-path = Jalur folder tidak valid
uri-bad-share = Nama share tidak valid

## Errors

error-system-service-missing = Layanan pemasangan sistem tidak diinstal
error-system-service-timeout = Layanan pemasangan sistem tidak menjawab tepat waktu
error-no-system-bus = Bus sistem tidak tersedia
error-password-not-text = Kata sandi bukan teks yang valid
error-password-line-break = Kata sandi berisi jeda baris atau karakter NUL
error-secret-not-memfd = Rahasianya harus berupa file memori yang tersegel
error-secret-not-sealed = File memori rahasia tidak disegel
error-secret-too-large = Rahasianya terlalu besar
error-keyring-store = Gantungan kunci tidak menyimpan kata sandi
error-invalid-field = Permintaan tidak valid ({ $field })
error-item-busy = Operasi lain pada item ini masih berjalan
error-no-such-item = Tidak ada barang seperti itu
error-no-such-location = Tidak ada lokasi jaringan seperti itu
error-too-many-locations = Terlalu banyak lokasi jaringan
error-files-open = File di dalamnya masih terbuka; tutup dan coba lagi
error-busy-programs = File di dalamnya dibuka di { $programs }. Tutup dan coba lagi, atau putuskan sambungan saja.
error-busy-programs-format = File di dalamnya dibuka di { $programs }. Tutup dan coba lagi.
error-missing-helper = { $feature } ({ $helper }) tidak diinstal
error-helper-start = Tidak dapat memulai pembantu: { $error }
error-helper-timeout = Perangkat atau server tidak merespons tepat waktu
error-cancelled = Dibatalkan

error-format-label = Nama tersebut terlalu panjang atau menggunakan karakter yang tidak diperbolehkan oleh sistem file ini
error-not-formattable = Hanya drive yang dapat dicabut yang dapat diformat di sini; gunakan Pengaturan untuk disk internal
error-prepare-unfinished = Drive telah dihapus, tetapi penyiapannya belum selesai. Pastikan drive terhubung, lalu coba lagi.
error-drive-busy = File di drive masih terbuka; tutup dan coba lagi
error-drive-not-allowed = Tidak diperbolehkan mengubah drive ini
error-drive-gone = Drivenya hilang
error-drive-pulled = Drive dicabut sebelum semua data selesai ditulis; file di dalamnya mungkin rusak
error-drive-timeout = Drive tidak merespons tepat waktu
error-udisks-missing = Layanan drive (UDdisks2) tidak tersedia
error-udisks-timeout = Layanan drive tidak menjawab
error-passphrase-refused = Frasa sandi tidak diterima
error-unlock-first = Buka kunci drive terlebih dahulu
error-no-filesystem = Drive yang tidak terkunci tidak memiliki sistem file
error-no-disc = Tidak ada disk di drive
error-not-removable = Volume ini tidak ada pada drive yang dapat dilepas
error-image-open = Tidak dapat membuka gambar: { $error }
error-not-image = Bukan file gambar disk
error-image-no-filesystem = Gambar tidak memiliki sistem file yang dapat dibaca komputer ini

error-phone-no-files = Ponsel tidak menawarkan filenya. Buka kuncinya dan pilih "Transfer file" di pengaturan USB
error-phone-busy = Program lain menggunakan telepon
error-phone-not-allowed = Akun ini mungkin tidak mengakses koneksi USB ponsel
error-phone-locked = Buka kunci ponsel dan izinkan akses file, lalu coba lagi
error-phone-failed = Ponsel tidak dapat dibuka: { $detail }
error-phone-gone = Telepon tidak lagi terhubung
error-iphone-trust = Buka kunci iPhone Anda dan ketuk “Percaya”, lalu coba lagi
error-iphone-not-ready = iPhone belum siap; buka kuncinya dan coba lagi
error-iphone-gone = iPhone tidak lagi terhubung
error-usbmuxd-missing = Layanan koneksi iPhone (usbmuxd) tidak berjalan
error-iphone-pair-failed = iPhone tidak dapat dipasangkan: { $detail }
error-iphone-failed = iPhone tidak dapat dibuka: { $detail }

error-login-refused = Nama pengguna atau kata sandi tidak diterima
error-server-no-answer = Server “{ $host }” tidak menjawab
error-server-no-answer-unnamed = Server tidak menjawab
error-server-not-found = Tidak dapat menemukan server “{ $host }” di jaringan
error-server-timeout = Server tidak menjawab tepat waktu
error-certificate = Sertifikat server tidak dipercaya
error-location-failed = Lokasi tidak dapat dibuka ({ $code }): { $detail }
error-sftp-failed = Koneksi SFTP gagal
error-no-such-folder = Folder tersebut tidak ada di server
error-not-sftp = Hanya lokasi SFTP yang memiliki kunci host
error-host-key-moved = Kunci server tidak lagi cocok dengan yang Anda konfirmasi
error-not-smb = Hanya server SMB yang memiliki share
error-choose-share = Pilih bagian terlebih dahulu
error-no-such-share = Server tidak memiliki share bernama “{ $share }”
error-no-cifs = Kernel sistem ini tidak memiliki klien SMB
error-smb1-only = “{ $host }” hanya menggunakan versi SMB yang lebih lama dan kurang aman (SMB1). Izinkan agar lokasi ini terhubung.
error-share-failed = Bagian yang dibagikan tidak dapat dipasang: { $detail }
error-nfs-missing = Dukungan NFS tidak diinstal
error-export-refused = Server menolak akses ke ekspor ini
error-export-failed = Ekspor tidak dapat dipasang: { $detail }

error-unknown-user = Pengguna tidak dikenal
error-unknown-caller = Permintaan tersebut tidak datang dari program yang dikenal
error-authorization-timeout = Waktu otorisasi habis
error-authorization-failed = Otorisasi gagal: { $error }
error-not-allowed = Anda tidak diperbolehkan melakukan mount di sini
error-registry = Layanan mount tidak dapat membaca daftar mountnya; lihat log sistem
error-mount-table = Tabel pemasangan sistem tidak dapat dibaca; lihat log sistem
error-too-many-pending = Terlalu banyak koneksi yang dibuat sekaligus; tunggu sampai mereka selesai
error-service-busy = Layanan pemasangan sedang sibuk; coba lagi sebentar lagi
error-too-many-mounts = Terlalu banyak tunggangan yang terbuka
error-shutting-down = Layanan pemasangan dimatikan
error-worker-failed = Pembantu pemasangan gagal: { $detail }
error-not-your-mount = Mount ini tidak dibuat untuk Anda oleh layanan mount
error-detach-failed = Mountnya tidak bisa dilepas
error-unmount-busy = File di dalamnya masih terbuka, atau server tidak menjawab; tutup, atau paksa pelepasannya
error-unmount-failed = Tidak dapat melepas: { $detail }
error-user-folder = Nama pengguna tidak dapat memberi nama folder media
error-mount-folder = Tidak dapat membuat folder pemasangan: { $error }
error-mount-folder-name = Tidak dapat memilih nama folder mount gratis

error-startup-protocol = Hanya lokasi SMB dan NFS yang dapat dipasang saat startup
error-startup-too-many = Terlalu banyak share yang diatur untuk dipasang saat startup
error-startup-store = Kata sandi tidak dapat disimpan: { $detail }
error-startup-decrypt = Kata sandi yang disimpan tidak dapat didekripsi

## Cloud drives

feature-cloud = Dukungan penggerak awan
cloud-signing-in-detail = Selesaikan masuk di browser Anda
notify-cloud-failed = { $service } tidak ditambahkan
error-cloud-denied = Proses masuk dibatalkan atau ditolak
error-cloud-unreachable = Layanan ini tidak dapat dijangkau; periksa koneksi internet
error-cloud-failed = Akun tidak dapat ditambahkan
error-cloud-timeout = Proses masuk tidak selesai tepat waktu
error-cloud-google-unavailable = Google Drive belum tersedia di komputer ini
error-cloud-unavailable = { $service } tidak dapat ditambahkan di komputer ini
error-cloud-server-invalid = Masukkan alamat server Nextcloud Anda, seperti cloud.example.com
error-cloud-server-https = Gunakan alamat https:// untuk server di internet
error-cloud-not-nextcloud = Server itu tidak menjawab sebagai server Nextcloud
error-cloud-one-at-a-time = Selesaikan sign-in yang sudah terbuka terlebih dahulu
error-prepare-interrupted = Persiapan belum selesai. Data mungkin telah terhapus. Periksa sambungan drive dan coba lagi.
error-relock = Drive gagal dikunci kembali. Drive mungkin masih terbuka.
