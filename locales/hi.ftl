# enzimos-mount: messages shown to people (errors, item names, notifications).
# Other catalogs fall back to en-US for missing messages.

## Item names and details

label-folder-on-host = { $folder } पर { $host }
label-protocol-on-host = { $protocol } पर { $host }
label-phone = फ़ोन
label-camera = कैमरा
label-ios-detail = iPhone या iPad
label-volume = वॉल्यूम
label-sized-volume = { $size } वॉल्यूम
label-disk-image = डिस्क छवि
label-optical-drive = दृस्टि सम्बन्धी अभियान
label-card-reader = कार्ड रीडर
size-bytes = { $count ->
    [one]{ $count } बाइट
   *[other]{ $count } बाइट्स
}
number-decimal-separator = { "." }
keyring-item-title = नेटवर्क स्थान "{ $label }"
feature-phones = फ़ोन समर्थन
feature-share-browsing = ब्राउज़िंग साझा करें

feature-sftp = SFTP समर्थन
feature-webdav-ftp = WebDAV और FTP समर्थन
## Notifications

notify-app-name = डिवाइस
notify-connected = { $device } कनेक्ट हुआ
notify-connected-phone = इसे अनलॉक करें और इसकी फ़ाइलें देखने के लिए इसकी USB सेटिंग्स में "फ़ाइल स्थानांतरण" चुनें।
notify-connected-ios = इसे अनलॉक करें और पूछे जाने पर "ट्रस्ट" पर टैप करें, फिर इसकी तस्वीरें देखने के लिए इसे खोलें।
notify-connected-camera = इसकी तस्वीरें देखने के लिए इसे खोलें.
notify-disconnected = { $device } डिस्कनेक्ट हो गया
notify-disconnected-body = कनेक्शन अप्रत्याशित रूप से समाप्त हो गया. इस पर फ़ाइलें अब उपलब्ध नहीं हैं.
notify-attention = { $device } को आपके ध्यान की आवश्यकता है
notify-attention-sign-in = साइन इन करने के लिए इसे फ़ाइलों में खोलें।
notify-attention-identity = सर्वर की पहचान जांचने के लिए इसे फ़ाइलों में खोलें।
notify-open-failed = { $device } खोला नहीं जा सका
notify-trust = इस कंप्यूटर पर { $device } पर भरोसा करें
notify-trust-body = iPhone को अनलॉक करें और "ट्रस्ट" पर टैप करें। आपके ऐसा करते ही इसकी तस्वीरें खुल जाती हैं।
notify-unplug = { $device } को अनप्लग किया जा सकता है
notify-unplug-body = इसकी फाइलें बंद हैं.
notify-not-responding = { $device } जवाब नहीं दे रहा है
notify-not-responding-body = इस पर फ़ाइलें तब तक नहीं खोली जा सकतीं जब तक यह दोबारा उत्तर न दे। आप इसे डिस्कनेक्ट कर सकते हैं.
notify-auto-failed = { $device } कनेक्ट नहीं हुआ
notify-auto-password = स्वचालित रूप से कनेक्ट होने से पहले इसे आपके पासवर्ड की आवश्यकता है। साइन इन करने के लिए इसे फ़ाइलों में खोलें।
notify-auto-identity = सर्वर की पहचान की पुष्टि होनी चाहिए. इसे जांचने के लिए इसे फाइलों में खोलें।
action-open = खोलें
action-reconnect = रिकनेक्ट
action-try-again = फिर कोशिश करें
action-disconnect = डिस्कनेक्ट करें

## Addresses

uri-control-characters = पते में नियंत्रण वर्ण हैं
uri-empty = एक सर्वर पता दर्ज करें
uri-too-long = पता बहुत लंबा है
uri-not-valid = पता मान्य नहीं है
uri-scheme = smb://, sftp://, nfs://, dav://, davs://, ftp:// या ftps:// का उपयोग करें
uri-password = पते में पासवर्ड न डालें; आपसे इसके लिए पूछा जाएगा
uri-query = पते में शामिल नहीं हो सकता है? या #
uri-no-host = पते में कोई सर्वर नाम नहीं है
uri-bad-host = सर्वर नाम मान्य नहीं है
uri-bad-user = उपयोगकर्ता नाम मान्य नहीं है
uri-bad-path = फ़ोल्डर पथ मान्य नहीं है
uri-bad-share = शेयर नाम मान्य नहीं है

## Errors

error-system-service-missing = सिस्टम माउंट सेवा स्थापित नहीं है
error-system-service-timeout = सिस्टम माउंट सेवा ने समय पर उत्तर नहीं दिया
error-no-system-bus = सिस्टम बस उपलब्ध नहीं है
error-password-not-text = पासवर्ड मान्य पाठ नहीं है
error-password-line-break = पासवर्ड में एक लाइन ब्रेक या NUL वर्ण होता है
error-secret-not-memfd = रहस्य एक सीलबंद मेमोरी फ़ाइल होनी चाहिए
error-secret-not-sealed = गुप्त मेमोरी फ़ाइल सील नहीं की गई है
error-secret-too-large = रहस्य बहुत बड़ा है
error-keyring-store = कीरिंग में पासवर्ड संग्रहीत नहीं था
error-invalid-field = अनुरोध मान्य नहीं है ({ $field })
error-item-busy = इस आइटम पर एक अन्य कार्रवाई अभी भी चल रही है
error-no-such-item = ऐसी कोई वस्तु नहीं है
error-no-such-location = ऐसा कोई नेटवर्क स्थान नहीं है
error-too-many-locations = बहुत सारे नेटवर्क स्थान
error-files-open = इस पर फ़ाइलें अभी भी खुली हैं; उन्हें बंद करें और पुनः प्रयास करें
error-busy-programs = इस पर फ़ाइलें { $programs } में खुली हैं। उन्हें बंद करें और पुनः प्रयास करें, या फिर भी डिस्कनेक्ट करें।
error-busy-programs-format = इस पर फ़ाइलें { $programs } में खुली हैं। उन्हें बंद करें और फिर से कोशिश करें।
error-missing-helper = { $feature } ({ $helper }) स्थापित नहीं है
error-helper-start = सहायक प्रारंभ नहीं हो सका: { $error }
error-helper-timeout = डिवाइस या सर्वर ने समय पर प्रतिक्रिया नहीं दी
error-cancelled = रद्द किया गया

error-format-label = वह नाम बहुत लंबा है या ऐसे वर्णों का उपयोग करता है जिनकी अनुमति यह फ़ाइल सिस्टम नहीं देता है
error-not-formattable = केवल वे ड्राइव जिन्हें अनप्लग किया जा सकता है, उन्हें यहां स्वरूपित किया जा सकता है; आंतरिक डिस्क के लिए सेटिंग्स का उपयोग करें
error-prepare-unfinished = ड्राइव मिटा दी गई, लेकिन उसकी तैयारी पूरी नहीं हुई। जाँचें कि वह कनेक्ट है और फिर से कोशिश करें।
error-drive-busy = ड्राइव पर फ़ाइलें अभी भी खुली हैं; उन्हें बंद करें और पुनः प्रयास करें
error-drive-not-allowed = इस ड्राइव को बदलने की अनुमति नहीं है
error-drive-gone = ड्राइव चला गया है
error-drive-pulled = लिखना पूरा होने से पहले ड्राइव निकाल दी गई; उस पर मौजूद फ़ाइलें खराब हो सकती हैं
error-drive-timeout = ड्राइव ने समय पर प्रतिक्रिया नहीं दी
error-udisks-missing = ड्राइव सेवा (UDisks2) उपलब्ध नहीं है
error-udisks-timeout = ड्राइव सेवा ने उत्तर नहीं दिया
error-passphrase-refused = पासफ़्रेज़ स्वीकार नहीं किया गया
error-unlock-first = सबसे पहले ड्राइव को अनलॉक करें
error-no-filesystem = अनलॉक की गई ड्राइव में कोई फ़ाइल सिस्टम नहीं है
error-no-disc = ड्राइव में कोई डिस्क नहीं है
error-not-removable = यह वॉल्यूम हटाने योग्य ड्राइव पर नहीं है
error-image-open = छवि नहीं खुल सकती: { $error }
error-not-image = डिस्क छवि फ़ाइल नहीं
error-image-no-filesystem = छवि में कोई फ़ाइल सिस्टम नहीं है जिसे यह कंप्यूटर पढ़ सके

error-phone-no-files = फ़ोन अपनी फ़ाइलें पेश नहीं कर रहा है. इसे अनलॉक करें और इसकी USB सेटिंग्स में "फ़ाइल स्थानांतरण" चुनें
error-phone-busy = एक अन्य प्रोग्राम फ़ोन का उपयोग कर रहा है
error-phone-not-allowed = यह खाता फ़ोन के USB कनेक्शन तक नहीं पहुंच सकता है
error-phone-locked = फ़ोन अनलॉक करें और फ़ाइल एक्सेस की अनुमति दें, फिर पुनः प्रयास करें
error-phone-failed = फ़ोन नहीं खोला जा सका: { $detail }
error-phone-gone = फ़ोन अब कनेक्ट नहीं है
error-iphone-trust = अपना iPhone अनलॉक करें और "ट्रस्ट" पर टैप करें, फिर पुनः प्रयास करें
error-iphone-not-ready = iPhone तैयार नहीं है; इसे अनलॉक करें और पुनः प्रयास करें
error-iphone-gone = iPhone अब कनेक्ट नहीं है
error-usbmuxd-missing = iPhone कनेक्शन सेवा (usbmuxd) नहीं चल रही है
error-iphone-pair-failed = iPhone को जोड़ा नहीं जा सका: { $detail }
error-iphone-failed = iPhone खोला नहीं जा सका: { $detail }

error-login-refused = उपयोगकर्ता नाम या पासवर्ड स्वीकार नहीं किया गया
error-server-no-answer = सर्वर "{ $host }" ने उत्तर नहीं दिया
error-server-no-answer-unnamed = सर्वर ने उत्तर नहीं दिया
error-server-not-found = नेटवर्क पर सर्वर "{ $host }" नहीं मिल सका
error-server-timeout = सर्वर ने समय पर जवाब नहीं दिया
error-certificate = सर्वर का प्रमाणपत्र विश्वसनीय नहीं है
error-location-failed = स्थान खोला नहीं जा सका ({ $code }): { $detail }
error-sftp-failed = SFTP कनेक्शन विफल रहा
error-no-such-folder = फ़ोल्डर सर्वर पर मौजूद नहीं है
error-not-sftp = केवल SFTP स्थानों पर होस्ट कुंजियाँ हैं
error-host-key-moved = सर्वर की कुंजी अब आपके द्वारा पुष्टि की गई कुंजी से मेल नहीं खाती है
error-not-smb = केवल SMB सर्वर के पास शेयर हैं
error-choose-share = पहले एक शेयर चुनें
error-no-such-share = सर्वर में "{ $share }" नाम का कोई शेयर नहीं है
error-no-cifs = इस सिस्टम के कर्नेल में कोई SMB क्लाइंट नहीं है
error-smb1-only = "{ $host }" केवल पुराने, कम सुरक्षित SMB संस्करण (SMB1) को बोलता है। इस स्थान को कनेक्ट करने के लिए इसे अनुमति दें.
error-share-failed = शेयर माउंट नहीं किया जा सका: { $detail }
error-nfs-missing = NFS समर्थन स्थापित नहीं है
error-export-refused = सर्वर ने इस निर्यात तक पहुंच से इनकार कर दिया
error-export-failed = निर्यात माउंट नहीं किया जा सका: { $detail }

error-unknown-user = अज्ञात उपयोगकर्ता
error-unknown-caller = अनुरोध किसी ज्ञात कार्यक्रम से नहीं आया था
error-authorization-timeout = प्राधिकरण का समय समाप्त हो गया
error-authorization-failed = प्राधिकरण विफल: { $error }
error-not-allowed = आपको यहां चढ़ने की अनुमति नहीं है
error-registry = माउंट सेवा अपनी माउंट की सूची नहीं पढ़ सकती है; सिस्टम लॉग देखें
error-mount-table = सिस्टम माउंट टेबल को पढ़ा नहीं जा सकता; सिस्टम लॉग देखें
error-too-many-pending = एक साथ बहुत सारे कनेक्शन स्थापित किये जा रहे हैं; उनके ख़त्म होने का इंतज़ार करें
error-service-busy = माउंट सेवा व्यस्त है; एक क्षण में पुनः प्रयास करें
error-too-many-mounts = बहुत सारे माउंट खुले हैं
error-shutting-down = माउंट सेवा बंद हो रही है
error-worker-failed = माउंट हेल्पर विफल: { $detail }
error-not-your-mount = यह माउंट माउंट सेवा द्वारा आपके लिए नहीं बनाया गया था
error-detach-failed = माउंट को अलग नहीं किया जा सका
error-unmount-busy = इस पर फ़ाइलें अभी भी खुली हैं, या सर्वर उत्तर नहीं दे रहा है; उन्हें बंद करें, या जबरदस्ती अनमाउंट करें
error-unmount-failed = अनमाउंट नहीं किया जा सका: { $detail }
error-user-folder = उपयोगकर्ता नाम किसी मीडिया फ़ोल्डर को नाम नहीं दे सकता
error-mount-folder = माउंट फ़ोल्डर नहीं बनाया जा सका: { $error }
error-mount-folder-name = निःशुल्क माउंट फ़ोल्डर नाम नहीं चुन सका

error-startup-protocol = स्टार्टअप पर केवल SMB और NFS स्थानों को माउंट किया जा सकता है
error-startup-too-many = स्टार्टअप पर बहुत सारे शेयर बढ़ने के लिए तैयार हैं
error-startup-store = पासवर्ड संग्रहीत नहीं किया जा सका: { $detail }
error-startup-decrypt = संग्रहीत पासवर्ड डिक्रिप्ट नहीं किया जा सका

## Cloud drives

feature-cloud = क्लाउड ड्राइव समर्थन
cloud-signing-in-detail = अपने ब्राउज़र में साइन इन करना समाप्त करें
notify-cloud-failed = { $service } नहीं जोड़ा गया
error-cloud-denied = साइन-इन रद्द कर दिया गया या अस्वीकार कर दिया गया
error-cloud-unreachable = सेवा तक नहीं पहुंचा जा सका; इंटरनेट कनेक्शन की जाँच करें
error-cloud-failed = खाता जोड़ा नहीं जा सका
error-cloud-timeout = साइन-इन समय पर समाप्त नहीं हुआ था
error-cloud-google-unavailable = Google Drive अभी इस कंप्यूटर पर उपलब्ध नहीं है
error-cloud-unavailable = { $service } को इस कंप्यूटर पर नहीं जोड़ा जा सकता
error-cloud-server-invalid = अपने Nextcloud सर्वर का पता दर्ज करें, जैसे कि Cloud.example.com
error-cloud-server-https = इंटरनेट पर सर्वर के लिए https:// पते का उपयोग करें
error-cloud-not-nextcloud = उस सर्वर ने Nextcloud सर्वर के रूप में उत्तर नहीं दिया
error-cloud-one-at-a-time = पहले वह साइन-इन समाप्त करें जो पहले से ही खुला है
error-prepare-interrupted = तैयारी पूरी नहीं हुई। डेटा मिट गया हो सकता है। ड्राइव का कनेक्शन जाँचें और फिर कोशिश करें।
error-relock = ड्राइव को फिर से लॉक नहीं किया जा सका। यह अभी भी अनलॉक हो सकती है।
