# enzimos-mount：向用户显示的消息（错误、项目名称、通知）。
# 其他目录中缺少的消息会回退到 en-US。

## 项目名称和详情

label-folder-on-host = { $host } 上的 { $folder }
label-protocol-on-host = { $host } 上的 { $protocol }
label-phone = 手机
label-camera = 相机
label-ios-detail = iPhone 或 iPad
label-volume = 卷
label-sized-volume = { $size } 卷
label-disk-image = 磁盘映像
label-optical-drive = 光盘驱动器
label-card-reader = 读卡器
size-bytes = { $count ->
    [one] { $count } 字节
   *[other] { $count } 字节
}
number-decimal-separator = { "." }
keyring-item-title = 网络位置“{ $label }”
feature-phones = 手机支持
feature-share-browsing = 共享浏览

feature-sftp = SFTP 支持
feature-webdav-ftp = WebDAV 和 FTP 支持
## 通知

notify-app-name = 设备
notify-connected = { $device } 已连接
notify-connected-phone = 请解锁设备，并在其 USB 设置中选择“文件传输”以查看文件。
notify-connected-ios = 请解锁设备，在出现提示时轻点“信任”，然后打开设备以查看照片。
notify-connected-camera = 打开设备以查看照片。
notify-disconnected = { $device } 已断开连接
notify-disconnected-body = 连接意外中断。其中的文件已不再可用。
notify-attention = { $device } 需要你的注意
notify-attention-sign-in = 在文件中打开以登录。
notify-attention-identity = 在文件中打开以检查服务器身份。
notify-open-failed = 无法打开 { $device }
notify-trust = 在 { $device } 上信任此电脑
notify-trust-body = 解锁 iPhone 并轻点“信任”。之后即可打开照片。
notify-unplug = 可以拔出 { $device }
notify-unplug-body = 其中的文件已关闭。
notify-not-responding = { $device } 无响应
notify-not-responding-body = 在设备恢复响应之前无法打开其中的文件。你可以断开设备连接。
notify-auto-failed = { $device } 未连接
notify-auto-password = 需要密码才能自动连接。请在文件中打开以登录。
notify-auto-identity = 必须确认服务器身份。请在文件中打开以检查。
action-open = 打开
action-reconnect = 重新连接
action-try-again = 再试一次
action-disconnect = 断开连接

## 地址

uri-control-characters = 地址包含控制字符
uri-empty = 请输入服务器地址
uri-too-long = 地址过长
uri-not-valid = 地址无效
uri-scheme = 请使用 smb://、sftp://、nfs://、dav://、davs://、ftp:// 或 ftps://
uri-password = 请勿在地址中输入密码；系统会另行要求输入
uri-query = 地址不得包含 ? 或 #
uri-no-host = 地址没有服务器名称
uri-bad-host = 服务器名称无效
uri-bad-user = 用户名无效
uri-bad-path = 文件夹路径无效
uri-bad-share = 共享名称无效

## 错误

error-system-service-missing = 未安装系统挂载服务
error-system-service-timeout = 系统挂载服务未及时响应
error-no-system-bus = 系统总线不可用
error-password-not-text = 密码不是有效文本
error-password-line-break = 密码包含换行符或 NUL 字符
error-secret-not-memfd = 机密必须是密封的内存文件
error-secret-not-sealed = 机密内存文件未密封
error-secret-too-large = 机密过大
error-keyring-store = 密钥环未存储密码
error-invalid-field = 请求无效（{ $field }）
error-item-busy = 此项目的另一项操作仍在运行
error-no-such-item = 没有此项目
error-no-such-location = 没有此网络位置
error-too-many-locations = 网络位置过多
error-files-open = 其中的文件仍处于打开状态；请关闭后重试
error-busy-programs = 其中的文件正在 { $programs } 中打开。请关闭后重试，或直接断开连接。
error-busy-programs-format = 其中的文件正在 { $programs } 中打开。请关闭后重试。
error-missing-helper = 未安装{ $feature }（{ $helper }）
error-helper-start = 无法启动辅助程序：{ $error }
error-helper-timeout = 设备或服务器未及时响应
error-cancelled = 已取消

error-format-label = 该名称过长，或包含此文件系统不允许的字符
error-not-formattable = 此处只能格式化可拔出的驱动器；内部磁盘请使用设置
error-prepare-unfinished = 驱动器已抹掉，但准备工作未完成。请检查它是否已连接，然后重试。
error-drive-busy = 驱动器上的文件仍处于打开状态；请关闭后重试
error-drive-not-allowed = 不允许更改此驱动器
error-drive-gone = 驱动器已消失
error-drive-pulled = 驱动器在写入完成前被拔出；其中的文件可能已损坏
error-drive-timeout = 驱动器未及时响应
error-udisks-missing = 驱动器服务（UDisks2）不可用
error-udisks-timeout = 驱动器服务未响应
error-passphrase-refused = 密码短语未被接受
error-unlock-first = 请先解锁驱动器
error-no-filesystem = 已解锁的驱动器没有文件系统
error-no-disc = 驱动器中没有光盘
error-not-removable = 此卷不在可移动驱动器上
error-image-open = 无法打开映像：{ $error }
error-not-image = 不是磁盘映像文件
error-image-no-filesystem = 映像中没有此电脑可读取的文件系统

error-phone-no-files = 手机未提供文件。请解锁手机，并在其 USB 设置中选择“文件传输”
error-phone-busy = 另一个程序正在使用手机
error-phone-not-allowed = 此账户不得访问手机的 USB 连接
error-phone-locked = 请解锁手机并允许文件访问，然后重试
error-phone-failed = 无法打开手机：{ $detail }
error-phone-gone = 手机已断开连接
error-iphone-trust = 请解锁 iPhone 并轻点“信任”，然后重试
error-iphone-not-ready = iPhone 尚未就绪；请解锁后重试
error-iphone-gone = iPhone 已断开连接
error-usbmuxd-missing = iPhone 连接服务（usbmuxd）未运行
error-iphone-pair-failed = 无法配对 iPhone：{ $detail }
error-iphone-failed = 无法打开 iPhone：{ $detail }

error-login-refused = 用户名或密码未被接受
error-server-no-answer = 服务器“{ $host }”未响应
error-server-no-answer-unnamed = 服务器未响应
error-server-not-found = 在网络上找不到服务器“{ $host }”
error-server-timeout = 服务器未及时响应
error-certificate = 服务器证书不受信任
error-location-failed = 无法打开位置（{ $code }）：{ $detail }
error-sftp-failed = SFTP 连接失败
error-no-such-folder = 服务器上不存在该文件夹
error-not-sftp = 只有 SFTP 位置具有主机密钥
error-host-key-moved = 服务器密钥不再与你确认的密钥匹配
error-not-smb = 只有 SMB 服务器具有共享
error-choose-share = 请先选择共享
error-no-such-share = 服务器没有名为“{ $share }”的共享
error-no-cifs = 此系统内核没有 SMB 客户端
error-smb1-only = “{ $host }”仅支持较旧、安全性较低的 SMB 版本（SMB1）。请允许此位置使用该版本以连接。
error-share-failed = 无法挂载共享：{ $detail }
error-nfs-missing = 未安装 NFS 支持
error-export-refused = 服务器拒绝访问此导出
error-export-failed = 无法挂载导出：{ $detail }

error-unknown-user = 未知用户
error-unknown-caller = 请求并非来自已知程序
error-authorization-timeout = 授权超时
error-authorization-failed = 授权失败：{ $error }
error-not-allowed = 你无权挂载到这里
error-registry = 挂载服务无法读取挂载列表；请查看系统日志
error-mount-table = 无法读取系统挂载表；请查看系统日志
error-too-many-pending = 同时建立的连接过多；请等待完成
error-service-busy = 挂载服务正忙；请稍后重试
error-too-many-mounts = 打开的挂载过多
error-shutting-down = 挂载服务正在关闭
error-worker-failed = 挂载辅助程序失败：{ $detail }
error-not-your-mount = 此挂载并非挂载服务为你创建
error-detach-failed = 无法分离挂载
error-unmount-busy = 其中的文件仍处于打开状态，或服务器未响应；请关闭文件，或强制卸载
error-unmount-failed = 无法卸载：{ $detail }
error-user-folder = 用户名不能用作媒体文件夹名称
error-mount-folder = 无法创建挂载文件夹：{ $error }
error-mount-folder-name = 无法选择可用的挂载文件夹名称

error-startup-protocol = 启动时只能挂载 SMB 和 NFS 位置
error-startup-too-many = 设置为启动时挂载的共享过多
error-startup-store = 无法存储密码：{ $detail }
error-startup-decrypt = 无法解密已存储的密码

## 云盘

feature-cloud = 云盘支持
cloud-signing-in-detail = 请在浏览器中完成登录
notify-cloud-failed = 未添加 { $service }
error-cloud-denied = 登录已取消或被拒绝
error-cloud-unreachable = 无法连接该服务；请检查互联网连接
error-cloud-failed = 无法添加账户
error-cloud-timeout = 登录未及时完成
error-cloud-google-unavailable = 此电脑尚不支持 Google 云端硬盘
error-cloud-unavailable = 此电脑无法添加 { $service }
error-cloud-server-invalid = 请输入 Nextcloud 服务器地址，例如 cloud.example.com
error-cloud-server-https = 互联网上的服务器请使用 https:// 地址
error-cloud-not-nextcloud = 该服务器未以 Nextcloud 服务器身份响应
error-cloud-one-at-a-time = 请先完成已经打开的登录
error-prepare-interrupted = 准备未完成。数据可能已被抹掉。请检查驱动器连接，然后重试。
error-relock = 无法重新锁定驱动器。它可能仍处于解锁状态。
