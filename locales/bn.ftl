# enzimos-mount: messages shown to people (errors, item names, notifications).
# Other catalogs fall back to en-US for missing messages.

## Item names and details

label-folder-on-host = { $host } এ { $folder }
label-protocol-on-host = { $host } এ { $protocol }
label-phone = ফোন
label-camera = ক্যামেরা
label-ios-detail = iPhone বা iPad
label-volume = ভলিউম
label-sized-volume = { $size } ভলিউম
label-disk-image = ডিস্ক ইমেজ
label-optical-drive = অপটিক্যাল ড্রাইভ
label-card-reader = কার্ড রিডার
size-bytes = { $count ->
    [one]{ $count } বাইট
   *[other]{ $count } বাইট
}
number-decimal-separator = { "." }
keyring-item-title = নেটওয়ার্ক অবস্থান "{ $label }"
feature-phones = ফোন সমর্থন
feature-share-browsing = শেয়ার ব্রাউজিং

feature-sftp = SFTP সমর্থন
feature-webdav-ftp = WebDAV এবং FTP সমর্থন
## Notifications

notify-app-name = ডিভাইস
notify-connected = { $device } সংযুক্ত
notify-connected-phone = এটিকে আনলক করুন এবং এর ফাইলগুলি দেখতে এর USB সেটিংসে "ফাইল স্থানান্তর" নির্বাচন করুন৷
notify-connected-ios = এটিকে আনলক করুন এবং জিজ্ঞাসা করা হলে "বিশ্বাস" এ আলতো চাপুন, তারপরে এর ফটোগুলি দেখতে এটি খুলুন৷
notify-connected-camera = এর ফটো দেখতে এটি খুলুন।
notify-disconnected = { $device } সংযোগ বিচ্ছিন্ন
notify-disconnected-body = সংযোগটি অপ্রত্যাশিতভাবে শেষ হয়েছে। এটিতে ফাইলগুলি আর উপলব্ধ নেই৷
notify-attention = { $device } আপনার মনোযোগ প্রয়োজন
notify-attention-sign-in = সাইন ইন করতে ফাইলে এটি খুলুন।
notify-attention-identity = সার্ভারের পরিচয় পরীক্ষা করতে ফাইলে এটি খুলুন।
notify-open-failed = { $device } খোলা যায়নি
notify-trust = এই কম্পিউটারটিকে { $device } এ বিশ্বাস করুন
notify-trust-body = iPhone আনলক করুন এবং "বিশ্বাস" এ আলতো চাপুন। এটির ফটোগুলি আপনি যত তাড়াতাড়ি খুলবেন।
notify-unplug = { $device } আনপ্লাগ করা যেতে পারে
notify-unplug-body = এর ফাইলগুলো বন্ধ।
notify-not-responding = { $device } সাড়া দিচ্ছে না
notify-not-responding-body = এটির ফাইলগুলি পুনরায় উত্তর না দেওয়া পর্যন্ত খোলা যাবে না। আপনি এটি সংযোগ বিচ্ছিন্ন করতে পারেন.
notify-auto-failed = { $device } সংযোগ হয়নি৷
notify-auto-password = এটি স্বয়ংক্রিয়ভাবে সংযোগ করার আগে এটি আপনার পাসওয়ার্ড প্রয়োজন. সাইন ইন করতে ফাইলে এটি খুলুন।
notify-auto-identity = সার্ভারের পরিচয় নিশ্চিত করতে হবে। এটি পরীক্ষা করতে ফাইলে খুলুন।
action-open = খুলুন
action-reconnect = পুনরায় সংযোগ করুন
action-try-again = আবার চেষ্টা করুন
action-disconnect = সংযোগ বিচ্ছিন্ন করুন

## Addresses

uri-control-characters = ঠিকানায় নিয়ন্ত্রণ অক্ষর রয়েছে
uri-empty = একটি সার্ভার ঠিকানা লিখুন
uri-too-long = ঠিকানাটা অনেক লম্বা
uri-not-valid = ঠিকানাটি বৈধ নয়
uri-scheme = smb://, sftp://, nfs://, dav://, davs://, ftp:// বা ftps:// ব্যবহার করুন
uri-password = ঠিকানায় পাসওয়ার্ড দেবেন না; আপনি এটি জন্য জিজ্ঞাসা করা হবে
uri-query = ঠিকানা থাকতে পারে না? অথবা #
uri-no-host = ঠিকানার কোনো সার্ভারের নাম নেই
uri-bad-host = সার্ভারের নাম বৈধ নয়
uri-bad-user = ব্যবহারকারীর নাম বৈধ নয়
uri-bad-path = ফোল্ডার পাথ বৈধ নয়
uri-bad-share = শেয়ার নাম বৈধ নয়

## Errors

error-system-service-missing = সিস্টেম মাউন্ট পরিষেবা ইনস্টল করা নেই
error-system-service-timeout = সিস্টেম মাউন্ট পরিষেবা সময়মত উত্তর দেয়নি
error-no-system-bus = সিস্টেম বাস উপলব্ধ নেই
error-password-not-text = পাসওয়ার্ডটি বৈধ পাঠ্য নয়
error-password-line-break = পাসওয়ার্ডে একটি লাইন বিরতি বা NUL অক্ষর রয়েছে
error-secret-not-memfd = গোপন একটি সিল মেমরি ফাইল হতে হবে
error-secret-not-sealed = গোপন মেমরি ফাইল সিল করা হয় না
error-secret-too-large = রহস্যটা অনেক বড়
error-keyring-store = কীরিং পাসওয়ার্ড সংরক্ষণ করেনি
error-invalid-field = অনুরোধটি বৈধ নয় ({ $field })
error-item-busy = এই আইটেমটির উপর আরেকটি অপারেশন এখনও চলছে
error-no-such-item = এমন কোনো আইটেম নেই
error-no-such-location = এই ধরনের কোন নেটওয়ার্ক অবস্থান নেই
error-too-many-locations = অনেক বেশি নেটওয়ার্ক অবস্থান
error-files-open = এটির ফাইলগুলি এখনও খোলা আছে; তাদের বন্ধ করুন এবং আবার চেষ্টা করুন
error-busy-programs = এটির ফাইলগুলি { $programs } এ খোলা আছে৷ সেগুলি বন্ধ করুন এবং আবার চেষ্টা করুন, অথবা যাইহোক সংযোগ বিচ্ছিন্ন করুন৷
error-busy-programs-format = এর ফাইলগুলি { $programs } এ খোলা আছে। সেগুলি বন্ধ করে আবার চেষ্টা করুন।
error-missing-helper = { $feature } ({ $helper }) ইনস্টল করা নেই
error-helper-start = সাহায্যকারী শুরু করা যায়নি: { $error }
error-helper-timeout = ডিভাইস বা সার্ভার সময়মতো সাড়া দেয়নি
error-cancelled = বাতিল

error-format-label = এই নামটি খুব দীর্ঘ বা অক্ষর ব্যবহার করে এই ফাইল সিস্টেমটি অনুমতি দেয় না
error-not-formattable = শুধুমাত্র আনপ্লাগ করা যেতে পারে এমন ড্রাইভগুলি এখানে ফর্ম্যাট করা যেতে পারে; অভ্যন্তরীণ ডিস্কের জন্য সেটিংস ব্যবহার করুন
error-prepare-unfinished = ড্রাইভটি মোছা হয়েছে, কিন্তু প্রস্তুতি শেষ হয়নি। এটি সংযুক্ত আছে কি না দেখে আবার চেষ্টা করুন।
error-drive-busy = ড্রাইভের ফাইলগুলি এখনও খোলা আছে; তাদের বন্ধ করুন এবং আবার চেষ্টা করুন
error-drive-not-allowed = এই ড্রাইভ পরিবর্তন করার অনুমতি নেই
error-drive-gone = ড্রাইভ চলে গেছে
error-drive-pulled = লেখা শেষ হওয়ার আগেই ড্রাইভটি খোলা হয়েছে; এর ফাইলগুলি ক্ষতিগ্রস্ত হতে পারে
error-drive-timeout = ড্রাইভ সময়মত সাড়া দেয়নি
error-udisks-missing = ড্রাইভ পরিষেবা (UDisks2) উপলব্ধ নেই৷
error-udisks-timeout = ড্রাইভ পরিষেবা উত্তর দেয়নি
error-passphrase-refused = পাসফ্রেজ গ্রহণ করা হয়নি
error-unlock-first = প্রথমে ড্রাইভটি আনলক করুন
error-no-filesystem = আনলকড ড্রাইভে কোনো ফাইল সিস্টেম নেই
error-no-disc = ড্রাইভে কোন ডিস্ক নেই
error-not-removable = এই ভলিউম অপসারণযোগ্য ড্রাইভে নেই
error-image-open = ছবিটি খুলতে পারে না: { $error }
error-not-image = একটি ডিস্ক ইমেজ ফাইল নয়
error-image-no-filesystem = এই কম্পিউটারটি পড়তে পারে এমন কোনো ফাইল সিস্টেম নেই

error-phone-no-files = ফোন তার ফাইল অফার করছে না. এটিকে আনলক করুন এবং এর USB সেটিংসে "ফাইল স্থানান্তর" নির্বাচন করুন৷
error-phone-busy = আরেকটি প্রোগ্রাম ফোন ব্যবহার করছে
error-phone-not-allowed = এই অ্যাকাউন্টটি ফোনের USB সংযোগ অ্যাক্সেস নাও করতে পারে৷
error-phone-locked = ফোন আনলক করুন এবং ফাইল অ্যাক্সেসের অনুমতি দিন, তারপর আবার চেষ্টা করুন
error-phone-failed = ফোন খোলা যায়নি: { $detail }
error-phone-gone = ফোনটি আর সংযুক্ত নেই
error-iphone-trust = আপনার iPhone আনলক করুন এবং "বিশ্বাস" এ আলতো চাপুন, তারপর আবার চেষ্টা করুন
error-iphone-not-ready = iPhone প্রস্তুত নয়; এটি আনলক করুন এবং আবার চেষ্টা করুন
error-iphone-gone = iPhone আর সংযুক্ত নেই৷
error-usbmuxd-missing = iPhone সংযোগ পরিষেবা (usbmuxd) চলছে না৷
error-iphone-pair-failed = iPhone পেয়ার করা যায়নি: { $detail }
error-iphone-failed = iPhone খোলা যায়নি: { $detail }

error-login-refused = ব্যবহারকারীর নাম বা পাসওয়ার্ড গ্রহণ করা হয়নি
error-server-no-answer = সার্ভার "{ $host }" উত্তর দেয়নি৷
error-server-no-answer-unnamed = সার্ভার উত্তর দেয়নি
error-server-not-found = নেটওয়ার্কে সার্ভার "{ $host }" খুঁজে পাওয়া যায়নি৷
error-server-timeout = সার্ভার সময়মত উত্তর দেয়নি
error-certificate = সার্ভারের শংসাপত্র বিশ্বস্ত নয়
error-location-failed = অবস্থানটি খোলা যায়নি ({ $code }): { $detail }
error-sftp-failed = SFTP সংযোগ ব্যর্থ হয়েছে৷
error-no-such-folder = ফোল্ডারটি সার্ভারে বিদ্যমান নেই৷
error-not-sftp = শুধুমাত্র SFTP অবস্থানে হোস্ট কী আছে
error-host-key-moved = সার্ভারের কী আপনি নিশ্চিত করেছেন তার সাথে আর মেলে না
error-not-smb = শুধুমাত্র SMB সার্ভারের শেয়ার আছে
error-choose-share = প্রথমে একটি শেয়ার বেছে নিন
error-no-such-share = সার্ভারের "{ $share }" নামে কোনো শেয়ার নেই
error-no-cifs = এই সিস্টেমের কার্নেলের কোনো SMB ক্লায়েন্ট নেই
error-smb1-only = "{ $host }" শুধুমাত্র একটি পুরানো, কম সুরক্ষিত SMB সংস্করণ (SMB1) বলে। এই অবস্থানের সাথে সংযোগ করার অনুমতি দিন।
error-share-failed = শেয়ারটি মাউন্ট করা যায়নি: { $detail }
error-nfs-missing = NFS সমর্থন ইনস্টল করা নেই
error-export-refused = সার্ভার এই এক্সপোর্ট অ্যাক্সেস প্রত্যাখ্যান
error-export-failed = রপ্তানি মাউন্ট করা যায়নি: { $detail }

error-unknown-user = অজানা ব্যবহারকারী
error-unknown-caller = অনুরোধ একটি পরিচিত প্রোগ্রাম থেকে আসেনি
error-authorization-timeout = অনুমোদনের সময় শেষ হয়েছে৷
error-authorization-failed = অনুমোদন ব্যর্থ হয়েছে: { $error }
error-not-allowed = আপনাকে এখানে মাউন্ট করার অনুমতি নেই
error-registry = মাউন্ট পরিষেবা তার মাউন্টের তালিকা পড়তে পারে না; সিস্টেম লগ দেখুন
error-mount-table = সিস্টেম মাউন্ট টেবিল পড়া যাবে না; সিস্টেম লগ দেখুন
error-too-many-pending = একসাথে অনেকগুলি সংযোগ স্থাপন করা হচ্ছে; তাদের শেষ করার জন্য অপেক্ষা করুন
error-service-busy = মাউন্ট পরিষেবা ব্যস্ত; কিছুক্ষণের মধ্যে আবার চেষ্টা করুন
error-too-many-mounts = অনেক মাউন্ট খোলা আছে
error-shutting-down = মাউন্ট পরিষেবা বন্ধ হয়ে যাচ্ছে
error-worker-failed = মাউন্ট সহায়ক ব্যর্থ হয়েছে: { $detail }
error-not-your-mount = এই মাউন্ট মাউন্ট পরিষেবা দ্বারা আপনার জন্য তৈরি করা হয়নি
error-detach-failed = মাউন্ট বিচ্ছিন্ন করা যাবে না
error-unmount-busy = এটির ফাইলগুলি এখনও খোলা আছে, বা সার্ভার উত্তর দিচ্ছে না; তাদের বন্ধ করুন, অথবা জোর করে আনমাউন্ট করুন
error-unmount-failed = আনমাউন্ট করা যায়নি: { $detail }
error-user-folder = ব্যবহারকারীর নাম একটি মিডিয়া ফোল্ডারের নাম দিতে পারে না
error-mount-folder = মাউন্ট ফোল্ডার তৈরি করা যায়নি: { $error }
error-mount-folder-name = একটি বিনামূল্যে মাউন্ট ফোল্ডার নাম নির্বাচন করা যায়নি

error-startup-protocol = শুধুমাত্র SMB এবং NFS অবস্থানগুলি স্টার্টআপে মাউন্ট করা যেতে পারে৷
error-startup-too-many = স্টার্টআপে অনেক বেশি শেয়ার মাউন্ট করার জন্য সেট করা আছে
error-startup-store = পাসওয়ার্ড সংরক্ষণ করা যায়নি: { $detail }
error-startup-decrypt = সংরক্ষিত পাসওয়ার্ডটি ডিক্রিপ্ট করা যায়নি

## Cloud drives

feature-cloud = ক্লাউড ড্রাইভ সমর্থন
cloud-signing-in-detail = আপনার ব্রাউজারে সাইন ইন করা শেষ করুন
notify-cloud-failed = { $service } যোগ করা হয়নি
error-cloud-denied = সাইন-ইন বাতিল বা প্রত্যাখ্যান করা হয়েছে৷
error-cloud-unreachable = সেবা পৌঁছানো যায়নি; ইন্টারনেট সংযোগ পরীক্ষা করুন
error-cloud-failed = অ্যাকাউন্ট যোগ করা যায়নি
error-cloud-timeout = সাইন-ইন সময়মতো শেষ হয়নি
error-cloud-google-unavailable = Google Drive এখনও এই কম্পিউটারে উপলব্ধ নয়৷
error-cloud-unavailable = এই কম্পিউটারে { $service } যোগ করা যাবে না
error-cloud-server-invalid = আপনার Nextcloud সার্ভারের ঠিকানা লিখুন, যেমন cloud.example.com
error-cloud-server-https = ইন্টারনেটে একটি সার্ভারের জন্য একটি https:// ঠিকানা ব্যবহার করুন৷
error-cloud-not-nextcloud = সেই সার্ভারটি একটি Nextcloud সার্ভার হিসাবে উত্তর দেয়নি৷
error-cloud-one-at-a-time = সাইন-ইন শেষ করুন যা আগে থেকেই খোলা আছে
error-prepare-interrupted = প্রস্তুতি শেষ হয়নি। ডেটা মুছে গিয়ে থাকতে পারে। ড্রাইভের সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।
error-relock = ড্রাইভটি আবার লক করা যায়নি। এটি এখনও আনলক থাকতে পারে।
