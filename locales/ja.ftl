# enzimos-mount: messages shown to people (errors, item names, notifications).
# Other catalogs fall back to en-US for missing messages.

## Item names and details

label-folder-on-host = { $folder }、{ $host }
label-protocol-on-host = { $protocol }、{ $host }
label-phone = 電話
label-camera = カメラ
label-ios-detail = iPhone または iPad
label-volume = ボリューム
label-sized-volume = { $size } ボリューム
label-disk-image = ディスクイメージ
label-optical-drive = 光学ドライブ
label-card-reader = カードリーダー
size-bytes = { $count ->
    [one]{ $count }バイト
   *[other]{ $count }バイト
}
number-decimal-separator = { "." }
keyring-item-title = ネットワークの場所「{ $label }」
feature-phones = 電話サポート
feature-share-browsing = 共有ブラウジング

feature-sftp = SFTP のサポート
feature-webdav-ftp = WebDAV および FTP のサポート
## Notifications

notify-app-name = デバイス
notify-connected = { $device } が接続されました
notify-connected-phone = ロックを解除し、USB 設定で「ファイル転送」を選択すると、そのファイルが表示されます。
notify-connected-ios = ロックを解除し、求められたら「信頼」をタップし、開いて写真を確認します。
notify-connected-camera = 開くと写真が表示されます。
notify-disconnected = { $device } が切断されました
notify-disconnected-body = 接続が予期せず終了しました。その上のファイルは利用できなくなりました。
notify-attention = { $device } は注意が必要です
notify-attention-sign-in = ファイルで開いてサインインします。
notify-attention-identity = ファイルで開いてサーバーの ID を確認します。
notify-open-failed = { $device }を開けませんでした
notify-trust = { $device } でこのコンピュータを信頼します
notify-trust-body = iPhone のロックを解除し、「信頼」をタップします。そうするとすぐに写真が開きます。
notify-unplug = { $device } は取り外し可能です
notify-unplug-body = ファイルは閉じられています。
notify-not-responding = { $device } が応答していません
notify-not-responding-body = 再度応答するまで、その上のファイルを開くことはできません。切断することができます。
notify-auto-failed = { $device } は接続されませんでした
notify-auto-password = 自動的に接続するにはパスワードが必要です。ファイルで開いてサインインします。
notify-auto-identity = サーバーの身元を確認する必要があります。ファイルで開いて確認してください。
action-open = 開く
action-reconnect = 再接続
action-try-again = 再試行
action-disconnect = 切断

## Addresses

uri-control-characters = アドレスに制御文字が含まれています
uri-empty = サーバーアドレスを入力してください
uri-too-long = 住所が長すぎます
uri-not-valid = 住所が無効です
uri-scheme = smb://, sftp://, nfs://, dav://, davs://, ftp:// または ftps:// を使用してください
uri-password = アドレスにパスワードを入力しないでください。あなたはそれを求められるでしょう
uri-query = アドレスには?を含めることはできません。または ＃
uri-no-host = アドレスにサーバー名がありません
uri-bad-host = サーバー名が無効です
uri-bad-user = ユーザー名が無効です
uri-bad-path = フォルダーのパスが無効です
uri-bad-share = 共有名が無効です

## Errors

error-system-service-missing = システムマウントサービスがインストールされていません
error-system-service-timeout = システム マウント サービスが時間内に応答しませんでした
error-no-system-bus = システムバスが利用できません
error-password-not-text = パスワードが有効なテキストではありません
error-password-line-break = パスワードに改行または NUL 文字が含まれています
error-secret-not-memfd = シークレットは封印されたメモリ ファイルでなければなりません
error-secret-not-sealed = 秘密の記憶ファイルは封印されていない
error-secret-too-large = 秘密が大きすぎる
error-keyring-store = キーリングにパスワードが保存されていませんでした
error-invalid-field = リクエストは無効です ({ $field })
error-item-busy = このアイテムに対する別の操作がまだ実行中です
error-no-such-item = そのような項目はありません
error-no-such-location = そのようなネットワークの場所はありません
error-too-many-locations = ネットワークの場所が多すぎます
error-files-open = その上のファイルはまだ開いたままです。それらを閉じて、もう一度試してください
error-busy-programs = その上のファイルは { $programs } で開かれています。それらを閉じて再試行するか、とにかく切断してください。
error-busy-programs-format = その上のファイルは { $programs } で開かれています。閉じてから再試行してください。
error-missing-helper = { $feature } ({ $helper }) がインストールされていません
error-helper-start = ヘルパーを開始できませんでした: { $error }
error-helper-timeout = デバイスまたはサーバーが時間内に応答しませんでした
error-cancelled = キャンセル済み

error-format-label = その名前は長すぎるか、このファイル システムで許可されていない文字を使用しています
error-not-formattable = ここでフォーマットできるのは、取り外し可能なドライブのみです。内蔵ディスクの設定を使用する
error-prepare-unfinished = ドライブは消去されましたが、準備が完了しませんでした。接続を確認して、もう一度お試しください。
error-drive-busy = ドライブ上のファイルはまだ開いたままです。それらを閉じて、もう一度試してください
error-drive-not-allowed = このドライブを変更することはできません
error-drive-gone = ドライブが消えた
error-drive-pulled = 書き込みが完了する前にドライブが取り外されました。ファイルが破損している可能性があります
error-drive-timeout = ドライブが時間内に応答しませんでした
error-udisks-missing = ドライブ サービス (UDisks2) が利用できない
error-udisks-timeout = ドライブサービスは応答しませんでした
error-passphrase-refused = パスフレーズが受け入れられませんでした
error-unlock-first = まずドライブのロックを解除してください
error-no-filesystem = ロックが解除されたドライブにはファイル システムがありません
error-no-disc = ドライブにディスクがありません
error-not-removable = このボリュームはリムーバブル ドライブ上にありません
error-image-open = 画像を開けません: { $error }
error-not-image = ディスクイメージファイルではありません
error-image-no-filesystem = イメージにはこのコンピュータが読み取れるファイル システムがありません

error-phone-no-files = 電話機はファイルを提供していません。ロックを解除し、USB 設定で「ファイル転送」を選択します
error-phone-busy = 別のプログラムが電話を使用しています
error-phone-not-allowed = このアカウントは電話の USB 接続にアクセスできない可能性があります
error-phone-locked = 電話のロックを解除してファイルへのアクセスを許可してから、もう一度試してください
error-phone-failed = 電話を開けませんでした: { $detail }
error-phone-gone = 電話が繋がらなくなりました
error-iphone-trust = iPhone のロックを解除し、「信頼」をタップして、もう一度お試しください
error-iphone-not-ready = iPhone は準備ができていません。ロックを解除してもう一度お試しください
error-iphone-gone = iPhone は接続されていません
error-usbmuxd-missing = iPhone 接続サービス (usbmuxd) が実行されていません
error-iphone-pair-failed = iPhone をペアリングできませんでした: { $detail }
error-iphone-failed = iPhone を開けませんでした: { $detail }

error-login-refused = ユーザー名またはパスワードが受け入れられませんでした
error-server-no-answer = サーバー「{ $host }」が応答しませんでした
error-server-no-answer-unnamed = サーバーが応答しませんでした
error-server-not-found = ネットワーク上でサーバー「{ $host }」が見つかりませんでした
error-server-timeout = サーバーは時間内に応答しませんでした
error-certificate = サーバーの証明書が信頼されていません
error-location-failed = 場所を開けませんでした ({ $code }): { $detail }
error-sftp-failed = SFTP 接続に失敗しました
error-no-such-folder = フォルダーがサーバー上に存在しません
error-not-sftp = SFTP の場所のみにホスト キーがあります
error-host-key-moved = サーバーのキーは確認したものと一致しなくなりました
error-not-smb = SMB サーバーのみが共有を持っています
error-choose-share = 最初に共有を選択してください
error-no-such-share = サーバーには「{ $share }」という名前の共有がありません
error-no-cifs = このシステムのカーネルには SMB クライアントがありません
error-smb1-only = 「{ $host }」は、古い、安全性の低い SMB バージョン (SMB1) のみを話します。この場所の接続を許可します。
error-share-failed = 共有をマウントできませんでした: { $detail }
error-nfs-missing = NFS サポートがインストールされていません
error-export-refused = サーバーがこのエクスポートへのアクセスを拒否しました
error-export-failed = エクスポートをマウントできませんでした: { $detail }

error-unknown-user = 不明なユーザー
error-unknown-caller = リクエストは既知のプログラムからのものではありませんでした
error-authorization-timeout = 認証がタイムアウトしました
error-authorization-failed = 認証に失敗しました: { $error }
error-not-allowed = ここにマウントすることは許可されていません
error-registry = マウント サービスはマウントのリストを読み取ることができません。システムログを参照してください
error-mount-table = システム マウント テーブルを読み取ることができません。システムログを参照してください
error-too-many-pending = 一度に設定される接続が多すぎます。彼らが終わるのを待ちます
error-service-busy = マウント サービスはビジー状態です。しばらくしてからもう一度試してください
error-too-many-mounts = 開いているマウントが多すぎます
error-shutting-down = マウント サービスがシャットダウンされています
error-worker-failed = マウント ヘルパーが失敗しました: { $detail }
error-not-your-mount = このマウントはマウント サービスによって作成されたものではありません
error-detach-failed = マウントが外せなかった
error-unmount-busy = その上のファイルがまだ開いているか、サーバーが応答していません。それらを閉じるか、強制的にアンマウントしてください
error-unmount-failed = アンマウントできませんでした: { $detail }
error-user-folder = ユーザー名ではメディア フォルダーに名前を付けることはできません
error-mount-folder = マウント フォルダーを作成できませんでした: { $error }
error-mount-folder-name = 空きマウントフォルダー名を選択できませんでした

error-startup-protocol = 起動時にマウントできるのは SMB および NFS の場所のみです
error-startup-too-many = 起動時にマウントするように設定されている共有が多すぎます
error-startup-store = パスワードを保存できませんでした: { $detail }
error-startup-decrypt = 保存されたパスワードを復号化できませんでした

## Cloud drives

feature-cloud = クラウドドライブのサポート
cloud-signing-in-detail = ブラウザでのサインインを完了する
notify-cloud-failed = { $service } は追加されませんでした
error-cloud-denied = サインインがキャンセルまたは拒否されました
error-cloud-unreachable = サービスに到達できませんでした。インターネット接続を確認してください
error-cloud-failed = アカウントを追加できませんでした
error-cloud-timeout = サインインが時間内に完了しませんでした
error-cloud-google-unavailable = Google Drive はこのコンピュータではまだ使用できません
error-cloud-unavailable = { $service } はこのコンピュータには追加できません
error-cloud-server-invalid = Nextcloud サーバーのアドレス (cloud.example.com など) を入力します。
error-cloud-server-https = インターネット上のサーバーには https:// アドレスを使用します
error-cloud-not-nextcloud = そのサーバーは Nextcloud サーバーとして応答しませんでした
error-cloud-one-at-a-time = すでに開いているサインインを先に終了してください
error-prepare-interrupted = 準備が完了しませんでした。データが消去された可能性があります。ドライブの接続を確認して、もう一度お試しください。
error-relock = ドライブを再ロックできませんでした。ロックが解除されたままの可能性があります。
