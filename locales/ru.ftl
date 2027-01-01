# enzimos-mount: messages shown to people (errors, item names, notifications).
# Other catalogs fall back to en-US for missing messages.

## Item names and details

label-folder-on-host = { $folder } на { $host }
label-protocol-on-host = { $protocol } на { $host }
label-phone = Телефон
label-camera = Камера
label-ios-detail = iPhone или iPad
label-volume = Том
label-sized-volume = { $size } Том
label-disk-image = Образ диска
label-optical-drive = Оптический привод
label-card-reader = Устройство чтения карт
size-bytes = { $count ->
    [one]{ $count } байт
   *[other]{ $count } байт
}
number-decimal-separator = { "." }
keyring-item-title = Сетевое расположение «{ $label }»
feature-phones = Поддержка по телефону
feature-share-browsing = Поделиться просмотром

feature-sftp = SFTP поддержка
feature-webdav-ftp = Поддержка WebDAV и FTP
## Notifications

notify-app-name = Устройства
notify-connected = { $device } подключен
notify-connected-phone = Разблокируйте его и выберите «Передача файлов» в настройках USB, чтобы увидеть файлы.
notify-connected-ios = Разблокируйте его и нажмите «Доверять», если появится запрос, затем откройте его, чтобы просмотреть фотографии.
notify-connected-camera = Откройте его, чтобы увидеть фотографии.
notify-disconnected = { $device } отключен
notify-disconnected-body = Соединение неожиданно прервалось. Файлы на нем больше не доступны.
notify-attention = { $device } требует вашего внимания
notify-attention-sign-in = Откройте его в Файлах, чтобы войти.
notify-attention-identity = Откройте его в «Файлах», чтобы проверить личность сервера.
notify-open-failed = { $device } не удалось открыть
notify-trust = Доверьте этому компьютеру на { $device }
notify-trust-body = Разблокируйте iPhone и нажмите «Доверять». Его фотографии открываются, как только вы это делаете.
notify-unplug = { $device } можно отключить
notify-unplug-body = Его файлы закрыты.
notify-not-responding = { $device } не отвечает
notify-not-responding-body = Файлы на нем невозможно открыть, пока он снова не ответит. Вы можете отключить его.
notify-auto-failed = { $device } не подключился
notify-auto-password = Прежде чем он сможет подключиться автоматически, ему нужен ваш пароль. Откройте его в Файлах, чтобы войти.
notify-auto-identity = Личность сервера должна быть подтверждена. Откройте его в «Файлах», чтобы проверить.
action-open = Открыть
action-reconnect = Восстановить соединение
action-try-again = Повторить попытку
action-disconnect = Отключиться

## Addresses

uri-control-characters = Адрес содержит управляющие символы
uri-empty = Введите адрес сервера
uri-too-long = Адрес слишком длинный
uri-not-valid = Адрес недействителен
uri-scheme = Используйте smb://, sftp://, nfs://, dav://, davs://, ftp:// или ftps://.
uri-password = Не ставьте пароль в адрес; тебя об этом попросят
uri-query = Адрес может не содержать ? или #
uri-no-host = Адрес не имеет имени сервера
uri-bad-host = Имя сервера недействительно
uri-bad-user = Имя пользователя недействительно
uri-bad-path = Путь к папке недействителен
uri-bad-share = Недопустимое имя общего ресурса.

## Errors

error-system-service-missing = Служба монтирования системы не установлена
error-system-service-timeout = Служба монтирования системы не ответила вовремя
error-no-system-bus = Системная шина недоступна
error-password-not-text = Пароль недействителен текст
error-password-line-break = Пароль содержит разрыв строки или символ NUL.
error-secret-not-memfd = Секрет должен быть запечатанным файлом памяти.
error-secret-not-sealed = Секретный файл памяти не запечатан.
error-secret-too-large = Секрет слишком велик
error-keyring-store = Брелок не сохранил пароль
error-invalid-field = Запрос недействителен ({ $field })
error-item-busy = Другая операция с этим объектом еще выполняется.
error-no-such-item = Нет такого предмета
error-no-such-location = Нет такого сетевого местоположения
error-too-many-locations = Слишком много сетевых расположений
error-files-open = Файлы на нем все еще открыты; закройте их и попробуйте еще раз
error-busy-programs = Файлы на нем открыты в { $programs }. Закройте их и повторите попытку или все равно отключитесь.
error-busy-programs-format = Файлы на нём открыты в { $programs }. Закройте их и повторите попытку.
error-missing-helper = { $feature } ({ $helper }) не установлен
error-helper-start = Не удалось запустить помощник: { $error }
error-helper-timeout = Устройство или сервер не ответили вовремя
error-cancelled = Отменено

error-format-label = Это имя слишком длинное или содержит символы, недопустимые в данной файловой системе.
error-not-formattable = Здесь можно форматировать только те диски, которые можно отключить; используйте настройки для внутренних дисков
error-prepare-unfinished = Диск стёрт, но его подготовка не завершена. Проверьте, что он подключён, и повторите попытку.
error-drive-busy = Файлы на диске все еще открыты; закройте их и попробуйте еще раз
error-drive-not-allowed = Не разрешено менять этот диск
error-drive-gone = Драйв пропал
error-drive-pulled = Накопитель отключён до завершения записи; файлы на нём могут быть повреждены
error-drive-timeout = Привод не ответил вовремя
error-udisks-missing = Служба диска (UDisks2) недоступна.
error-udisks-timeout = Драйв-сервис не ответил
error-passphrase-refused = Парольная фраза не принята
error-unlock-first = Сначала разблокируйте диск
error-no-filesystem = Разблокированный диск не имеет файловой системы
error-no-disc = В приводе нет диска
error-not-removable = Этот том не находится на съемном диске
error-image-open = Невозможно открыть изображение: { $error }
error-not-image = Не файл образа диска
error-image-no-filesystem = У изображения нет файловой системы, которую может прочитать этот компьютер.

error-phone-no-files = The phone is not offering its files. Разблокируйте его и выберите «Передача файлов» в настройках USB.
error-phone-busy = Другая программа использует телефон
error-phone-not-allowed = Эта учетная запись может не иметь доступа к соединению USB телефона.
error-phone-locked = Разблокируйте телефон и разрешите доступ к файлам, затем повторите попытку
error-phone-failed = Телефон не удалось открыть: { $detail }
error-phone-gone = Телефон больше не подключен
error-iphone-trust = Разблокируйте свой iPhone и нажмите «Доверять», затем повторите попытку.
error-iphone-not-ready = The iPhone is not ready; разблокируй его и попробуй еще раз
error-iphone-gone = iPhone больше не подключен
error-usbmuxd-missing = Служба подключения iPhone (usbmuxd) не запущена.
error-iphone-pair-failed = iPhone не удалось создать пару: { $detail }
error-iphone-failed = iPhone не удалось открыть: { $detail }

error-login-refused = Имя пользователя или пароль не были приняты
error-server-no-answer = Сервер «{ $host }» не ответил
error-server-no-answer-unnamed = Сервер не ответил
error-server-not-found = Не удалось найти сервер «{ $host }» в сети.
error-server-timeout = Сервер не ответил вовремя
error-certificate = Сертификат сервера не является доверенным
error-location-failed = Не удалось открыть локацию ({ $code }): { $detail }.
error-sftp-failed = Соединение SFTP не удалось
error-no-such-folder = Папка не существует на сервере
error-not-sftp = Только в местоположениях SFTP есть ключи хоста.
error-host-key-moved = Ключ сервера больше не соответствует тому, который вы подтвердили.
error-not-smb = Только серверы SMB имеют общие ресурсы.
error-choose-share = Сначала выберите акцию
error-no-such-share = На сервере нет общего ресурса с именем «{ $share }».
error-no-cifs = Ядро этой системы не имеет клиента SMB.
error-smb1-only = “{ $host }” only speaks an older, less secure SMB version (SMB1). Разрешите этому местоположению подключиться.
error-share-failed = Не удалось смонтировать общий ресурс: { $detail }.
error-nfs-missing = Поддержка NFS не установлена
error-export-refused = Сервер отказал в доступе к этому экспорту
error-export-failed = Не удалось смонтировать экспорт: { $detail }.

error-unknown-user = Неизвестный пользователь
error-unknown-caller = Запрос пришел не от известной программы
error-authorization-timeout = Время авторизации истекло
error-authorization-failed = Авторизация не удалась: { $error }
error-not-allowed = Вам не разрешено монтировать здесь
error-registry = Служба монтирования не может прочитать свой список монтирований; посмотреть системный журнал
error-mount-table = Таблица монтирования системы не может быть прочитана; посмотреть системный журнал
error-too-many-pending = Одновременно устанавливается слишком много подключений; подожди, пока они закончат
error-service-busy = Служба монтирования занята; попробуй еще раз через минуту
error-too-many-mounts = Слишком много креплений открыто
error-shutting-down = Служба монтирования закрывается
error-worker-failed = Сбой помощника монтирования: { $detail }
error-not-your-mount = Это крепление не было создано для вас службой монтирования.
error-detach-failed = Крепление не удалось отсоединить
error-unmount-busy = Файлы на нем все еще открыты, либо сервер не отвечает; закройте их или принудительно размонтируйте
error-unmount-failed = Не удалось размонтировать: { $detail }
error-user-folder = Имя пользователя не может называть папку мультимедиа.
error-mount-folder = Не удалось создать папку монтирования: { $error }.
error-mount-folder-name = Не удалось выбрать имя папки для свободного монтирования.

error-startup-protocol = При запуске можно подключать только SMB и NFS
error-startup-too-many = Слишком много общих ресурсов настроено для монтирования при запуске.
error-startup-store = Не удалось сохранить пароль: { $detail }
error-startup-decrypt = Сохраненный пароль не удалось расшифровать

## Cloud drives

feature-cloud = Поддержка облачного диска
cloud-signing-in-detail = Завершите вход в браузере
notify-cloud-failed = { $service } не был добавлен
error-cloud-denied = Вход был отменен или отклонен
error-cloud-unreachable = Служба не может быть достигнута; проверьте подключение к Интернету
error-cloud-failed = Не удалось добавить учетную запись
error-cloud-timeout = Вход не был завершен вовремя
error-cloud-google-unavailable = Google Drive пока недоступен на этом компьютере
error-cloud-unavailable = { $service } невозможно добавить на этот компьютер
error-cloud-server-invalid = Введите адрес сервера Nextcloud, например cloud.example.com
error-cloud-server-https = Используйте адрес https:// для сервера в Интернете.
error-cloud-not-nextcloud = Этот сервер не ответил как сервер Nextcloud.
error-cloud-one-at-a-time = Сначала завершите вход в систему, которая уже открыта.
error-prepare-interrupted = Подготовка не завершена. Данные могли быть удалены. Проверьте подключение диска и повторите попытку.
error-relock = Не удалось снова заблокировать диск. Возможно, он всё ещё разблокирован.
