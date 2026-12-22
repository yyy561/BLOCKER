#!/usr/bin/env bash
set -e

cat << 'EOF' > app/src/main/res/xml/locales_config.xml
<?xml version="1.0" encoding="utf-8"?>
<locale-config xmlns:android="http://schemas.android.com/apk/res/android">
    <locale android:name="ar-EG" />
    <locale android:name="en" />
</locale-config>
EOF

cat << 'EOF' > app/src/main/res/xml/accessibility_service_config.xml
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged|typeWindowContentChanged|typeViewTextChanged|typeViewFocused"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagDefault|flagRetrieveInteractiveWindows|flagReportViewIds|flagIncludeNotImportantViews"
    android:canRetrieveWindowContent="true"
    android:description="@string/accessibility_service_desc"
    android:notificationTimeout="40" />
EOF

cat << 'EOF' > app/src/main/res/xml/device_admin_receiver.xml
<?xml version="1.0" encoding="utf-8"?>
<device-admin>
    <uses-policies>
        <force-lock />
    </uses-policies>
</device-admin>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_shield_mono.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M12,2L4,5.5V11.2C4,16.4 7.4,21.2 12,22.5C16.6,21.2 20,16.4 20,11.2V5.5L12,2ZM10.8,15.6L7.4,12.2L8.8,10.8L10.8,12.8L15.4,8.2L16.8,9.6L10.8,15.6Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_settings.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#E2E8F0"
        android:pathData="M19.14,12.94C19.18,12.64 19.2,12.33 19.2,12C19.2,11.67 19.18,11.36 19.14,11.06L21.16,9.48C21.34,9.34 21.39,9.08 21.28,8.87L19.36,5.55C19.25,5.34 19,5.26 18.79,5.34L16.41,6.3C15.92,5.92 15.38,5.61 14.8,5.37L14.44,2.84C14.41,2.61 14.21,2.45 13.98,2.45H10.14C9.91,2.45 9.71,2.61 9.68,2.84L9.32,5.37C8.74,5.61 8.2,5.92 7.71,6.3L5.33,5.34C5.12,5.26 4.87,5.34 4.76,5.55L2.84,8.87C2.73,9.08 2.78,9.34 2.96,9.48L4.98,11.06C4.94,11.36 4.92,11.67 4.92,12C4.92,12.33 4.94,12.64 4.98,12.94L2.96,14.52C2.78,14.66 2.73,14.92 2.84,15.13L4.76,18.45C4.87,18.66 5.12,18.74 5.33,18.66L7.71,17.7C8.2,18.08 8.74,18.39 9.32,18.63L9.68,21.16C9.71,21.39 9.91,21.55 10.14,21.55H13.98C14.21,21.55 14.41,21.39 14.44,21.16L14.8,18.63C15.38,18.39 15.92,18.08 16.41,17.7L18.79,18.66C19,18.74 19.25,18.66 19.36,18.45L21.28,15.13C21.39,14.92 21.34,14.66 21.16,14.52L19.14,12.94ZM12.06,15.4C10.18,15.4 8.66,13.88 8.66,12C8.66,10.12 10.18,8.6 12.06,8.6C13.94,8.6 15.46,10.12 15.46,12C15.46,13.88 13.94,15.4 12.06,15.4Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_back.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:autoMirrored="true"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F3F6FA"
        android:pathData="M20,11H7.83L13.42,5.41L12,4L4,12L12,20L13.41,18.59L7.83,13H20V11Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_launcher_background.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#09131C"
        android:pathData="M0,0h108v108h-108z" />
    <path
        android:fillColor="#0F2924"
        android:pathData="M0,0L108,0L108,65Q54,90 0,60Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_launcher_foreground.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#10B981"
        android:pathData="M54,22L28,33.5V52.5C28,69.5 39.2,85 54,89.5C68.8,85 80,69.5 80,52.5V33.5L54,22Z" />
    <path
        android:fillColor="#081219"
        android:pathData="M54,29L34,38V52.5C34,66 42.5,78 54,82C65.5,78 74,66 74,52.5V38L54,29Z" />
    <path
        android:fillColor="#34D399"
        android:pathData="M49.5,63.2L41,54.7L44.5,51.2L49.5,56.2L63.5,42.2L67,45.7L49.5,63.2Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

cp app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml
cp app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml app/src/main/res/mipmap-anydpi-v33/ic_launcher.xml
cp app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml app/src/main/res/mipmap-anydpi-v33/ic_launcher_round.xml

cat << 'EOF' > app/src/main/res/drawable/bg_hero_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="135"
        android:startColor="#102C26"
        android:centerColor="#0E1D25"
        android:endColor="#0C131C" />
    <corners android:radius="24dp" />
    <stroke
        android:width="1dp"
        android:color="#3810B981" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_glass_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#111924" />
    <corners android:radius="20dp" />
    <stroke
        android:width="1dp"
        android:color="#1E2A3B" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_stat_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#131C28" />
    <corners android:radius="18dp" />
    <stroke
        android:width="1dp"
        android:color="#223042" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_btn_primary.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="0"
        android:startColor="#10B981"
        android:endColor="#059669" />
    <corners android:radius="16dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_lock_screen.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="270"
        android:startColor="#1B0D14"
        android:centerColor="#0D121B"
        android:endColor="#070A0F" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pin_input.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#0C121B" />
    <corners android:radius="14dp" />
    <stroke
        android:width="1.2dp"
        android:color="#2D3E52" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_chip.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#192534" />
    <corners android:radius="999dp" />
    <stroke
        android:width="1dp"
        android:color="#2C3D52" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/values/colors.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="bg_canvas">#080C12</color>
    <color name="bg_surface">#111924</color>
    <color name="bg_surface_elevated">#182230</color>
    <color name="accent_emerald">#10B981</color>
    <color name="accent_emerald_soft">#34D399</color>
    <color name="accent_gold">#F59E0B</color>
    <color name="accent_crimson">#EF4444</color>
    <color name="text_primary">#F3F6FA</color>
    <color name="text_secondary">#94A3B8</color>
    <color name="divider_subtle">#1E293B</color>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.Blocker" parent="Theme.Material3.Dark.NoActionBar">
        <item name="colorPrimary">@color/accent_emerald</item>
        <item name="colorSecondary">@color/accent_gold</item>
        <item name="android:windowBackground">@color/bg_canvas</item>
        <item name="android:statusBarColor">@color/bg_canvas</item>
        <item name="android:navigationBarColor">@color/bg_canvas</item>
        <item name="android:fontFamily">sans-serif</item>
        <item name="android:textColorPrimary">@color/text_primary</item>
        <item name="android:textColorSecondary">@color/text_secondary</item>
    </style>

    <style name="Theme.Blocker.Lock" parent="Theme.Blocker">
        <item name="android:windowBackground">#090C12</item>
        <item name="android:statusBarColor">#1B0D14</item>
        <item name="android:navigationBarColor">#070A0F</item>
    </style>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">BLOCKER</string>
    <string name="app_tagline">حماية صارمة وتركيز كامل</string>

    <string name="notification_channel_name">درع المواقع (VPN)</string>
    <string name="notification_channel_desc">حظر المواقع الإباحية قبل التحميل</string>
    <string name="guard_channel_name">درع الشاشة المباشر</string>
    <string name="guard_channel_desc">تغطية تلقائية للنساء والمحتوى الإباحي</string>

    <string name="vpn_notif_title">درع BLOCKER شغال</string>
    <string name="vpn_notif_desc">المواقع الإباحية محظورة تلقائياً قبل الفتح</string>
    <string name="guard_notif_title">التغطية السوداء المباشرة مفعّلة</string>
    <string name="guard_notif_desc">مراقبة سريعة للفيديوهات والصور في كل التطبيقات</string>

    <string name="accessibility_service_label">حماية BLOCKER الذكية</string>
    <string name="accessibility_service_desc">حظر البحث الإباحي في X والمتصفح الخفي، قفل التطبيقات، وحساب الوقت المتبقي ومنع حذف التطبيق</string>
    <string name="device_admin_label">حماية منع حذف BLOCKER</string>
    <string name="device_admin_desc">منع مسح التطبيق أو تعطيله</string>
    <string name="admin_disable_warning">تحذير: تعطيل هذه الصلاحية يوقف حماية BLOCKER ويسمح بمسح التطبيق.</string>

    <string name="search_blocked_toast">تم حظر محتوى أو بحث إباحي فوراً!</string>
    <string name="porn_kicked_toast">تم رصد محتوى إباحي وإغلاق التطبيق لحمايتك</string>

    <string name="hero_protected">الحماية الكاملة شغّالة</string>
    <string name="hero_partial">الحماية شغّالة جزئياً — فعّل كل الدروع</string>
    <string name="hero_off">الحماية واقفة دلوقتي</string>
    <string name="hero_sub_ready">جدار المواقع + التغطية السوداء السريعة جاهزين</string>
    <string name="hero_sub_setup">كمّل الأذونات تحت عشان الحماية تبقى 100%</string>

    <string name="btn_start_all">تشغيل الحماية الكاملة الآن</string>
    <string name="btn_stop_guard">إيقاف التغطية المباشرة</string>
    <string name="streak_days_fmt">%d يوم نظافة</string>
    <string name="streak_sub">كل يوم بيعدي وإنت ثابت بيقربك من هدفك</string>

    <string name="stat_sites">مواقع اتحظرت</string>
    <string name="stat_blurs">لقطات اتغطت</string>
    <string name="stat_searches">بحث اتمنع</string>
    <string name="stat_kicks">خروج إجباري</string>

    <string name="section_shields">الدروع السريعة</string>
    <string name="toggle_vpn_title">حظر المواقع الإباحية (VPN)</string>
    <string name="toggle_vpn_desc">يقفل كل المواقع الإباحية قبل ما تدخل حتى في المتصفح الخفي</string>
    <string name="toggle_live_guard_title">الغطاء الأسود السريع للفيديو والصور</string>
    <string name="toggle_live_guard_desc">يغطي أي بنت فوراً بالأسود الصلب ويمشي مع الحركة في X وباقي التطبيقات</string>
    <string name="toggle_female_title">تغطية النساء تلقائياً</string>
    <string name="toggle_nsfw_title">كشف وطرد الإباحية فوراً</string>

    <string name="section_tools">أدوات التركيز والقفل</string>
    <string name="card_apps_title">قفل التطبيقات بباسورد</string>
    <string name="card_apps_desc">اختار التطبيقات اللي عاوز تقفلها وحط لكل تطبيق باسورد خاص</string>
    <string name="card_limits_title">الليمت اليومي والأسبوعي والشهري</string>
    <string name="card_limits_desc">حدد وقتك على الموبايل والتطبيقات + الأيقونة العائمة للوقت</string>
    <string name="card_settings_title">الإعدادات وقفل الأمان الصارم</string>
    <string name="card_settings_desc">تغيير اللغة، الحساسية، الرقم السري الرئيسي، ومنع الحذف</string>

    <string name="section_perms">الأذونات المطلوبة على OPPO Android 14</string>
    <string name="perm_overlay">الظهور فوق التطبيقات (للغطاء الأسود والأيقونة)</string>
    <string name="perm_accessibility">إمكانية الوصول (حماية X والمتصفح الخفي ومنع المسح)</string>
    <string name="perm_usage">مراقبة وقت الاستخدام (لليمت اليومي/الأسبوعي/الشهري)</string>
    <string name="perm_admin">صلاحية مسؤول الجهاز (منع إلغاء التثبيت)</string>
    <string name="perm_battery">استثناء البطارية في OPPO (عشان ما يقفش بعد القفل)</string>
    <string name="perm_ok">مفعّل</string>
    <string name="perm_fix">فعّل دلوقتي</string>

    <string name="apps_title">قفل التطبيقات بباسورد</string>
    <string name="apps_search_hint">ابحث عن تطبيق…</string>
    <string name="apps_set_pin">باسورد خاص</string>
    <string name="apps_pin_custom_set">باسورد خاص مفعّل</string>
    <string name="apps_pin_master">يستخدم الباسورد الرئيسي</string>
    <string name="apps_pin_dialog_title">تعيين باسورد لتطبيق %s</string>
    <string name="apps_pin_hint">اكتب الباسورد الجديد (سيبه فاضي لاستخدام الرئيسي)</string>

    <string name="limits_title">حدود الاستخدام (يوم / أسبوع / شهر)</string>
    <string name="limits_phone_title">الليمت الكلي للموبايل بالكامل (بالدقائق)</string>
    <string name="limits_daily_hint">يومي (دقيقة)</string>
    <string name="limits_weekly_hint">أسبوعي (دقيقة)</string>
    <string name="limits_monthly_hint">شهري (دقيقة)</string>
    <string name="limits_save_phone">حفظ ليميت الموبايل</string>
    <string name="limits_saved">تم حفظ الحدود بنجاح</string>
    <string name="limits_floating_toggle">إظهار الأيقونة الصغيرة للوقت المتبقي فوق الفيديو</string>
    <string name="limits_app_edit">تعديل الليمت</string>
    <string name="limits_today_fmt">استخدام اليوم: %d د</string>
    <string name="limits_none">بدون ليميت</string>

    <string name="settings_title">الإعدادات والأمان الصارم</string>
    <string name="set_lang_title">لغة التطبيق</string>
    <string name="set_lang_eg">المصرية</string>
    <string name="set_lang_en">English</string>
    <string name="set_master_pin">الرقم السري الرئيسي (لفتح التطبيقات ومنع الحذف)</string>
    <string name="set_master_pin_btn">تعيين / تغيير الرقم السري</string>
    <string name="set_solid_black">غطاء أسود صلب 100% (بدون شفافية)</string>
    <string name="set_kick_porn">طرد وإغلاق التطبيق فوراً عند رصد إباحية</string>
    <string name="set_search_guard">حظر البحث الإباحي في X والمتصفح الخفي</string>
    <string name="set_anti_tamper">منع حذف التطبيق والدخول لإعداداته بدون باسورد</string>
    <string name="set_strict_lock">القفل الصارم (يمنع إيقاف الحماية بسهولة)</string>
    <string name="set_sensitivity">حساسية التغطية السريعة</string>
    <string name="sens_normal">عادية</string>
    <string name="sens_high">عالية</string>
    <string name="sens_max">أقصى سرعة وقوة</string>
    <string name="set_reset_streak">تصفير عداد الأيام</string>
    <string name="set_anti_uninstall_note">ملاحظة مهمّة لأندرويد 14 (OPPO): عشان التطبيق ما يتمسحش نهائي حتى في أول ثانية بعد الريستارت، فعّل «إمكانية الوصول» + «مسؤول الجهاز» + استثناء البطارية. ولو عايز تقفل زرار الحذف من النظام نفسه نهائياً، فعّل Device Owner من الكمبيوتر.</string>
    <string name="set_restricted_tip">لو أندرويد 14 قالك «إعداد مقيد» عند تفعيل إمكانية الوصول: ادخل معلومات التطبيق -> الـ 3 نقط فوق -> السماح بالإعدادات المقيدة.</string>

    <string name="lock_abdulrahman_msg">اقفل يا عبدالرحمن بطل تشوف ريلزات وذاكر وشوف مستقبلك افضل من تضييع الوقت في حاجه مالهاش لازمه</string>
    <string name="lock_title_limit">خلصت وقتك المحدد!</string>
    <string name="lock_title_app">التطبيق ده مقفول</string>
    <string name="lock_title_porn">تم حظر محتوى غير لائق</string>
    <string name="lock_title_admin">منطقة محمية — اكتب الباسورد</string>
    <string name="lock_pin_hint">اكتب الباسورد لفتح التطبيق</string>
    <string name="lock_btn_unlock">فتح بالباسورد</string>
    <string name="lock_btn_home">اقفل وارجع للشاشة الرئيسية</string>
    <string name="lock_wrong_pin">الباسورد غلط! ركّز في مستقبلك</string>
    <string name="lock_no_pin_set">اعمل رقم سري الأول من الإعدادات</string>
    <string name="btn_save">حفظ</string>
    <string name="btn_cancel">إلغاء</string>
    <string name="pin_saved">تم حفظ الرقم السري</string>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values-en/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">BLOCKER</string>
    <string name="app_tagline">Strict Protection &amp; Deep Focus</string>

    <string name="notification_channel_name">Site Shield (VPN)</string>
    <string name="notification_channel_desc">Blocks adult websites before loading</string>
    <string name="guard_channel_name">Live Screen Guard</string>
    <string name="guard_channel_desc">Real-time black cover for women &amp; explicit media</string>

    <string name="vpn_notif_title">BLOCKER Shield Active</string>
    <string name="vpn_notif_desc">Adult sites are blocked before connecting</string>
    <string name="guard_notif_title">Live Black Cover Active</string>
    <string name="guard_notif_desc">Fast video and image scanning across apps</string>

    <string name="accessibility_service_label">BLOCKER Smart Guard</string>
    <string name="accessibility_service_desc">Blocks adult searches in X &amp; incognito, locks apps, tracks usage limits and blocks uninstall</string>
    <string name="device_admin_label">BLOCKER Anti-Uninstall</string>
    <string name="device_admin_desc">Prevents uninstalling or disabling BLOCKER</string>
    <string name="admin_disable_warning">Warning: Disabling this allows uninstalling BLOCKER.</string>

    <string name="search_blocked_toast">Explicit search or website blocked!</string>
    <string name="porn_kicked_toast">Explicit content detected — exiting app</string>

    <string name="hero_protected">Full Protection Active</string>
    <string name="hero_partial">Partially Active — Enable All Shields</string>
    <string name="hero_off">Protection Is Off</string>
    <string name="hero_sub_ready">DNS Blocker + Fast Black Cover are ready</string>
    <string name="hero_sub_setup">Grant all permissions below for 100% protection</string>

    <string name="btn_start_all">Activate Full Protection</string>
    <string name="btn_stop_guard">Stop Live Cover</string>
    <string name="streak_days_fmt">%d Clean Days</string>
    <string name="streak_sub">Every day clean brings you closer to your future</string>

    <string name="stat_sites">Sites Blocked</string>
    <string name="stat_blurs">Frames Covered</string>
    <string name="stat_searches">Searches Blocked</string>
    <string name="stat_kicks">Auto Exits</string>

    <string name="section_shields">Quick Shields</string>
    <string name="toggle_vpn_title">Block Porn Sites (VPN)</string>
    <string name="toggle_vpn_desc">Blocks adult domains before loading even in Incognito</string>
    <string name="toggle_live_guard_title">Fast Black Cover for Videos &amp; Images</string>
    <string name="toggle_live_guard_desc">Covers women instantly in solid black and tracks movement in X &amp; apps</string>
    <string name="toggle_female_title">Auto-Cover Women</string>
    <string name="toggle_nsfw_title">Detect &amp; Kick Porn Instantly</string>

    <string name="section_tools">Focus &amp; App Locks</string>
    <string name="card_apps_title">Lock Apps with Passwords</string>
    <string name="card_apps_desc">Lock selected apps with separate custom passwords</string>
    <string name="card_limits_title">Daily, Weekly &amp; Monthly Limits</string>
    <string name="card_limits_desc">Set app &amp; phone limits + floating remaining-time badge</string>
    <string name="card_settings_title">Settings &amp; Strict Lock</string>
    <string name="card_settings_desc">Language, sensitivity, master PIN &amp; anti-uninstall</string>

    <string name="section_perms">Required Permissions (OPPO Android 14)</string>
    <string name="perm_overlay">Display Over Apps (Black Cover &amp; Timer Badge)</string>
    <string name="perm_accessibility">Accessibility Guard (X, Incognito &amp; Anti-Uninstall)</string>
    <string name="perm_usage">Usage Access (Daily / Weekly / Monthly Limits)</string>
    <string name="perm_admin">Device Admin (Anti-Uninstall Guard)</string>
    <string name="perm_battery">OPPO Battery Unrestricted (Survives Sleep &amp; Reboot)</string>
    <string name="perm_ok">Active</string>
    <string name="perm_fix">Enable</string>

    <string name="apps_title">App Password Lock</string>
    <string name="apps_search_hint">Search apps…</string>
    <string name="apps_set_pin">App PIN</string>
    <string name="apps_pin_custom_set">Custom PIN set</string>
    <string name="apps_pin_master">Uses Master PIN</string>
    <string name="apps_pin_dialog_title">Set Password for %s</string>
    <string name="apps_pin_hint">New PIN (leave empty to use Master PIN)</string>

    <string name="limits_title">Usage Limits (Day / Week / Month)</string>
    <string name="limits_phone_title">Total Phone Limit (Minutes)</string>
    <string name="limits_daily_hint">Daily (min)</string>
    <string name="limits_weekly_hint">Weekly (min)</string>
    <string name="limits_monthly_hint">Monthly (min)</string>
    <string name="limits_save_phone">Save Phone Limits</string>
    <string name="limits_saved">Limits saved</string>
    <string name="limits_floating_toggle">Show floating remaining-time badge on apps</string>
    <string name="limits_app_edit">Set Limit</string>
    <string name="limits_today_fmt">Today: %d min</string>
    <string name="limits_none">No limit</string>

    <string name="settings_title">Settings &amp; Strict Security</string>
    <string name="set_lang_title">App Language</string>
    <string name="set_lang_eg">Egyptian Arabic</string>
    <string name="set_lang_en">English</string>
    <string name="set_master_pin">Master Security PIN</string>
    <string name="set_master_pin_btn">Set / Change Master PIN</string>
    <string name="set_solid_black">100% Solid Black Cover (Zero Transparency)</string>
    <string name="set_kick_porn">Auto-Exit App When Porn Detected</string>
    <string name="set_search_guard">Block Explicit Search in X &amp; Incognito</string>
    <string name="set_anti_tamper">Lock App Settings &amp; Uninstall with PIN</string>
    <string name="set_strict_lock">Strict Lock Mode</string>
    <string name="set_sensitivity">Detection Speed &amp; Sensitivity</string>
    <string name="sens_normal">Normal</string>
    <string name="sens_high">High</string>
    <string name="sens_max">Maximum</string>
    <string name="set_reset_streak">Reset Clean Days Counter</string>
    <string name="set_anti_uninstall_note">Important for Android 14 (OPPO): Enable Accessibility + Device Admin + Battery Unrestricted so BLOCKER guards against uninstall and survives reboots. For OS-level locked uninstall, set Device Owner via ADB.</string>
    <string name="set_restricted_tip">If Android 14 shows "Restricted setting" for Accessibility: App Info -> 3 dots -> Allow restricted settings.</string>

    <string name="lock_abdulrahman_msg">Close it Abdulrahman! Stop watching reels, study and focus on your future instead of wasting time on useless stuff.</string>
    <string name="lock_title_limit">Time Limit Reached!</string>
    <string name="lock_title_app">This App Is Locked</string>
    <string name="lock_title_porn">Explicit Content Blocked</string>
    <string name="lock_title_admin">Protected Area — Enter PIN</string>
    <string name="lock_pin_hint">Enter password to unlock</string>
    <string name="lock_btn_unlock">Unlock with PIN</string>
    <string name="lock_btn_home">Close &amp; Go Home</string>
    <string name="lock_wrong_pin">Wrong PIN! Focus on your future.</string>
    <string name="lock_no_pin_set">Please set a Master PIN in Settings first.</string>
    <string name="btn_save">Save</string>
    <string name="btn_cancel">Cancel</string>
    <string name="pin_saved">PIN saved</string>
</resources>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg_canvas"
    android:fillViewport="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="18dp">

        <!-- Header -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingBottom="14dp">

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:orientation="vertical">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:letterSpacing="0.08"
                    android:text="@string/app_name"
                    android:textColor="@color/text_primary"
                    android:textSize="24sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="@string/app_tagline"
                    android:textColor="@color/text_secondary"
                    android:textSize="13sp" />
            </LinearLayout>

            <TextView
                android:id="@+id/btnQuickLang"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginEnd="10dp"
                android:background="@drawable/bg_pill_chip"
                android:paddingHorizontal="14dp"
                android:paddingVertical="8dp"
                android:text="EN / مصري"
                android:textColor="@color/accent_emerald_soft"
                android:textSize="12sp"
                android:textStyle="bold" />

            <ImageButton
                android:id="@+id/btnOpenSettingsTop"
                android:layout_width="42dp"
                android:layout_height="42dp"
                android:background="@drawable/bg_pill_chip"
                android:contentDescription="@string/card_settings_title"
                android:padding="9dp"
                android:src="@drawable/ic_settings" />
        </LinearLayout>

        <!-- Hero Card -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:background="@drawable/bg_hero_card"
            android:orientation="vertical"
            android:padding="20dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:id="@+id/tvStreakDays"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_pill_chip"
                    android:paddingHorizontal="12dp"
                    android:paddingVertical="6dp"
                    android:textColor="@color/accent_gold"
                    android:textSize="13sp"
                    android:textStyle="bold" />

                <View
                    android:layout_width="0dp"
                    android:layout_height="1dp"
                    android:layout_weight="1" />

                <TextView
                    android:id="@+id/tvHeroStatusBadge"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:textColor="@color/accent_emerald_soft"
                    android:textSize="12sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <TextView
                android:id="@+id/tvHeroTitle"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                android:text="@string/hero_off"
                android:textColor="@color/text_primary"
                android:textSize="21sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/tvHeroSub"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:text="@string/hero_sub_setup"
                android:textColor="@color/text_secondary"
                android:textSize="13sp" />

            <TextView
                android:id="@+id/btnMasterProtect"
                android:layout_width="match_parent"
                android:layout_height="50dp"
                android:layout_marginTop="16dp"
                android:background="@drawable/bg_btn_primary"
                android:gravity="center"
                android:text="@string/btn_start_all"
                android:textColor="#04120D"
                android:textSize="15sp"
                android:textStyle="bold" />
        </LinearLayout>

        <!-- Stats 2x2 -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:orientation="horizontal">

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginEnd="6dp"
                android:layout_weight="1"
                android:background="@drawable/bg_stat_card"
                android:orientation="vertical"
                android:padding="14dp">

                <TextView
                    android:id="@+id/tvStatSites"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="0"
                    android:textColor="@color/accent_emerald_soft"
                    android:textSize="22sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="@string/stat_sites"
                    android:textColor="@color/text_secondary"
                    android:textSize="12sp" />
            </LinearLayout>

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="6dp"
                android:layout_weight="1"
                android:background="@drawable/bg_stat_card"
                android:orientation="vertical"
                android:padding="14dp">

                <TextView
                    android:id="@+id/tvStatBlurs"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="0"
                    android:textColor="@color/accent_gold"
                    android:textSize="22sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="@string/stat_blurs"
                    android:textColor="@color/text_secondary"
                    android:textSize="12sp" />
            </LinearLayout>
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:orientation="horizontal">

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginEnd="6dp"
                android:layout_weight="1"
                android:background="@drawable/bg_stat_card"
                android:orientation="vertical"
                android:padding="14dp">

                <TextView
                    android:id="@+id/tvStatSearches"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="0"
                    android:textColor="#38BDF8"
                    android:textSize="22sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="@string/stat_searches"
                    android:textColor="@color/text_secondary"
                    android:textSize="12sp" />
            </LinearLayout>

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="6dp"
                android:layout_weight="1"
                android:background="@drawable/bg_stat_card"
                android:orientation="vertical"
                android:padding="14dp">

                <TextView
                    android:id="@+id/tvStatKicks"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="0"
                    android:textColor="@color/accent_crimson"
                    android:textSize="22sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="@string/stat_kicks"
                    android:textColor="@color/text_secondary"
                    android:textSize="12sp" />
            </LinearLayout>
        </LinearLayout>

        <!-- Quick Shields -->
        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="18dp"
            android:layout_marginBottom="8dp"
            android:text="@string/section_shields"
            android:textColor="@color/text_secondary"
            android:textSize="13sp"
            android:textStyle="bold" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchVpn"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/toggle_vpn_title"
                android:textColor="@color/text_primary"
                android:textSize="15sp" />

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginBottom="10dp"
                android:text="@string/toggle_vpn_desc"
                android:textColor="@color/text_secondary"
                android:textSize="12sp" />

            <View
                android:layout_width="match_parent"
                android:layout_height="1dp"
                android:background="@color/divider_subtle" />

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchLiveGuard"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="8dp"
                android:text="@string/toggle_live_guard_title"
                android:textColor="@color/text_primary"
                android:textSize="15sp" />

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginBottom="10dp"
                android:text="@string/toggle_live_guard_desc"
                android:textColor="@color/text_secondary"
                android:textSize="12sp" />

            <View
                android:layout_width="match_parent"
                android:layout_height="1dp"
                android:background="@color/divider_subtle" />

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchFemaleBlur"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="6dp"
                android:text="@string/toggle_female_title"
                android:textColor="@color/text_primary"
                android:textSize="14sp" />

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchNsfwBlur"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/toggle_nsfw_title"
                android:textColor="@color/text_primary"
                android:textSize="14sp" />
        </LinearLayout>

        <!-- Focus & Tools -->
        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="18dp"
            android:layout_marginBottom="8dp"
            android:text="@string/section_tools"
            android:textColor="@color/text_secondary"
            android:textSize="13sp"
            android:textStyle="bold" />

        <LinearLayout
            android:id="@+id/cardAppBlocker"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/card_apps_title"
                android:textColor="@color/text_primary"
                android:textSize="16sp"
                android:textStyle="bold" />

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="3dp"
                android:text="@string/card_apps_desc"
                android:textColor="@color/text_secondary"
                android:textSize="12sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/cardLimits"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/card_limits_title"
                android:textColor="@color/text_primary"
                android:textSize="16sp"
                android:textStyle="bold" />

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="3dp"
                android:text="@string/card_limits_desc"
                android:textColor="@color/text_secondary"
                android:textSize="12sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/cardSettings"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/card_settings_title"
                android:textColor="@color/text_primary"
                android:textSize="16sp"
                android:textStyle="bold" />

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="3dp"
                android:text="@string/card_settings_desc"
                android:textColor="@color/text_secondary"
                android:textSize="12sp" />
        </LinearLayout>

        <!-- Permissions Checklist -->
        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="18dp"
            android:layout_marginBottom="8dp"
            android:text="@string/section_perms"
            android:textColor="@color/text_secondary"
            android:textSize="13sp"
            android:textStyle="bold" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginBottom="24dp"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="14dp">

            <TextView
                android:id="@+id/btnPermOverlay"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:paddingVertical="10dp"
                android:textColor="@color/text_primary"
                android:textSize="13sp" />

            <TextView
                android:id="@+id/btnPermAccessibility"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:paddingVertical="10dp"
                android:textColor="@color/text_primary"
                android:textSize="13sp" />

            <TextView
                android:id="@+id/btnPermUsage"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:paddingVertical="10dp"
                android:textColor="@color/text_primary"
                android:textSize="13sp" />

            <TextView
                android:id="@+id/btnPermAdmin"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:paddingVertical="10dp"
                android:textColor="@color/text_primary"
                android:textSize="13sp" />

            <TextView
                android:id="@+id/btnPermBattery"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:paddingVertical="10dp"
                android:textColor="@color/text_primary"
                android:textSize="13sp" />
        </LinearLayout>

    </LinearLayout>
</ScrollView>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_app_blocker.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg_canvas"
    android:orientation="vertical"
    android:padding="16dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingBottom="12dp">

        <ImageButton
            android:id="@+id/btnBackApps"
            android:layout_width="40dp"
            android:layout_height="40dp"
            android:background="@drawable/bg_pill_chip"
            android:src="@drawable/ic_back" />

        <TextView
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="12dp"
            android:layout_weight="1"
            android:text="@string/apps_title"
            android:textColor="@color/text_primary"
            android:textSize="20sp"
            android:textStyle="bold" />
    </LinearLayout>

    <EditText
        android:id="@+id/etSearchApps"
        android:layout_width="match_parent"
        android:layout_height="48dp"
        android:layout_marginBottom="12dp"
        android:background="@drawable/bg_pin_input"
        android:hint="@string/apps_search_hint"
        android:inputType="text"
        android:paddingHorizontal="16dp"
        android:textColor="@color/text_primary"
        android:textColorHint="@color/text_secondary"
        android:textSize="14sp" />

    <ListView
        android:id="@+id/lvApps"
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:divider="@android:color/transparent"
        android:dividerHeight="8dp" />
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/item_app_row.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:background="@drawable/bg_glass_card"
    android:gravity="center_vertical"
    android:orientation="horizontal"
    android:padding="12dp">

    <ImageView
        android:id="@+id/ivAppIcon"
        android:layout_width="42dp"
        android:layout_height="42dp" />

    <LinearLayout
        android:layout_width="0dp"
        android:layout_height="wrap_content"
        android:layout_marginHorizontal="12dp"
        android:layout_weight="1"
        android:orientation="vertical">

        <TextView
            android:id="@+id/tvAppName"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:textColor="@color/text_primary"
            android:textSize="15sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tvAppPinStatus"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:textColor="@color/text_secondary"
            android:textSize="12sp" />
    </LinearLayout>

    <TextView
        android:id="@+id/btnSetAppPin"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_marginEnd="8dp"
        android:background="@drawable/bg_pill_chip"
        android:paddingHorizontal="10dp"
        android:paddingVertical="6dp"
        android:text="@string/apps_set_pin"
        android:textColor="@color/accent_emerald_soft"
        android:textSize="11sp"
        android:textStyle="bold" />

    <com.google.android.material.switchmaterial.SwitchMaterial
        android:id="@+id/switchLockApp"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content" />
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_limits.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg_canvas"
    android:orientation="vertical"
    android:padding="16dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingBottom="10dp">

        <ImageButton
            android:id="@+id/btnBackLimits"
            android:layout_width="40dp"
            android:layout_height="40dp"
            android:background="@drawable/bg_pill_chip"
            android:src="@drawable/ic_back" />

        <TextView
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="12dp"
            android:layout_weight="1"
            android:text="@string/limits_title"
            android:textColor="@color/text_primary"
            android:textSize="19sp"
            android:textStyle="bold" />
    </LinearLayout>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="@drawable/bg_hero_card"
        android:orientation="vertical"
        android:padding="14dp">

        <TextView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:text="@string/limits_phone_title"
            android:textColor="@color/text_primary"
            android:textSize="14sp"
            android:textStyle="bold" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:orientation="horizontal">

            <EditText
                android:id="@+id/etPhoneDaily"
                android:layout_width="0dp"
                android:layout_height="44dp"
                android:layout_marginEnd="6dp"
                android:layout_weight="1"
                android:background="@drawable/bg_pin_input"
                android:gravity="center"
                android:hint="@string/limits_daily_hint"
                android:inputType="number"
                android:textColor="@color/text_primary"
                android:textColorHint="@color/text_secondary"
                android:textSize="12sp" />

            <EditText
                android:id="@+id/etPhoneWeekly"
                android:layout_width="0dp"
                android:layout_height="44dp"
                android:layout_marginHorizontal="3dp"
                android:layout_weight="1"
                android:background="@drawable/bg_pin_input"
                android:gravity="center"
                android:hint="@string/limits_weekly_hint"
                android:inputType="number"
                android:textColor="@color/text_primary"
                android:textColorHint="@color/text_secondary"
                android:textSize="12sp" />

            <EditText
                android:id="@+id/etPhoneMonthly"
                android:layout_width="0dp"
                android:layout_height="44dp"
                android:layout_marginStart="6dp"
                android:layout_weight="1"
                android:background="@drawable/bg_pin_input"
                android:gravity="center"
                android:hint="@string/limits_monthly_hint"
                android:inputType="number"
                android:textColor="@color/text_primary"
                android:textColorHint="@color/text_secondary"
                android:textSize="12sp" />
        </LinearLayout>

        <com.google.android.material.switchmaterial.SwitchMaterial
            android:id="@+id/switchFloatingTimer"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="8dp"
            android:text="@string/limits_floating_toggle"
            android:textColor="@color/text_primary"
            android:textSize="13sp" />

        <TextView
            android:id="@+id/btnSavePhoneLimits"
            android:layout_width="match_parent"
            android:layout_height="42dp"
            android:layout_marginTop="6dp"
            android:background="@drawable/bg_btn_primary"
            android:gravity="center"
            android:text="@string/limits_save_phone"
            android:textColor="#04120D"
            android:textSize="14sp"
            android:textStyle="bold" />
    </LinearLayout>

    <ListView
        android:id="@+id/lvLimits"
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_marginTop="12dp"
        android:layout_weight="1"
        android:divider="@android:color/transparent"
        android:dividerHeight="8dp" />
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/item_limit_row.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:background="@drawable/bg_glass_card"
    android:gravity="center_vertical"
    android:orientation="horizontal"
    android:padding="12dp">

    <ImageView
        android:id="@+id/ivLimitAppIcon"
        android:layout_width="40dp"
        android:layout_height="40dp" />

    <LinearLayout
        android:layout_width="0dp"
        android:layout_height="wrap_content"
        android:layout_marginHorizontal="12dp"
        android:layout_weight="1"
        android:orientation="vertical">

        <TextView
            android:id="@+id/tvLimitAppName"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:textColor="@color/text_primary"
            android:textSize="15sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tvLimitSummary"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:textColor="@color/text_secondary"
            android:textSize="12sp" />
    </LinearLayout>

    <TextView
        android:id="@+id/btnEditAppLimit"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:background="@drawable/bg_pill_chip"
        android:paddingHorizontal="12dp"
        android:paddingVertical="8dp"
        android:text="@string/limits_app_edit"
        android:textColor="@color/accent_emerald_soft"
        android:textSize="12sp"
        android:textStyle="bold" />
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_settings.xml
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg_canvas"
    android:fillViewport="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="16dp">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingBottom="14dp">

            <ImageButton
                android:id="@+id/btnBackSettings"
                android:layout_width="40dp"
                android:layout_height="40dp"
                android:background="@drawable/bg_pill_chip"
                android:src="@drawable/ic_back" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="12dp"
                android:text="@string/settings_title"
                android:textColor="@color/text_primary"
                android:textSize="20sp"
                android:textStyle="bold" />
        </LinearLayout>

        <!-- Language -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="@string/set_lang_title"
                android:textColor="@color/text_primary"
                android:textSize="15sp"
                android:textStyle="bold" />

            <RadioGroup
                android:id="@+id/rgLanguage"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="8dp"
                android:orientation="horizontal">

                <RadioButton
                    android:id="@+id/rbLangEg"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="@string/set_lang_eg"
                    android:textColor="@color/text_primary" />

                <RadioButton
                    android:id="@+id/rbLangEn"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="@string/set_lang_en"
                    android:textColor="@color/text_primary" />
            </RadioGroup>
        </LinearLayout>

        <!-- Master PIN -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="12dp"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/set_master_pin"
                android:textColor="@color/text_primary"
                android:textSize="15sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/btnSetMasterPin"
                android:layout_width="match_parent"
                android:layout_height="44dp"
                android:layout_marginTop="10dp"
                android:background="@drawable/bg_btn_primary"
                android:gravity="center"
                android:text="@string/set_master_pin_btn"
                android:textColor="#04120D"
                android:textSize="14sp"
                android:textStyle="bold" />
        </LinearLayout>

        <!-- Toggles -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="12dp"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchSolidBlack"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/set_solid_black"
                android:textColor="@color/text_primary" />

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchKickPorn"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/set_kick_porn"
                android:textColor="@color/text_primary" />

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchSearchGuard"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/set_search_guard"
                android:textColor="@color/text_primary" />

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchAntiTamper"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/set_anti_tamper"
                android:textColor="@color/text_primary" />

            <com.google.android.material.switchmaterial.SwitchMaterial
                android:id="@+id/switchStrictLock"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:text="@string/set_strict_lock"
                android:textColor="@color/text_primary" />
        </LinearLayout>

        <!-- Sensitivity -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="12dp"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="@string/set_sensitivity"
                android:textColor="@color/text_primary"
                android:textSize="15sp"
                android:textStyle="bold" />

            <RadioGroup
                android:id="@+id/rgSensitivity"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="8dp"
                android:orientation="horizontal">

                <RadioButton
                    android:id="@+id/rbSensNormal"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="@string/sens_normal"
                    android:textColor="@color/text_primary" />

                <RadioButton
                    android:id="@+id/rbSensHigh"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="@string/sens_high"
                    android:textColor="@color/text_primary" />

                <RadioButton
                    android:id="@+id/rbSensMax"
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="@string/sens_max"
                    android:textColor="@color/text_primary" />
            </RadioGroup>
        </LinearLayout>

        <!-- Notes & Reset -->
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="12dp"
            android:layout_marginBottom="24dp"
            android:background="@drawable/bg_glass_card"
            android:orientation="vertical"
            android:padding="16dp">

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:lineSpacingMultiplier="1.25"
                android:text="@string/set_anti_uninstall_note"
                android:textColor="@color/text_secondary"
                android:textSize="12sp" />

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="8dp"
                android:lineSpacingMultiplier="1.25"
                android:text="@string/set_restricted_tip"
                android:textColor="@color/accent_gold"
                android:textSize="12sp" />

            <TextView
                android:id="@+id/btnResetStreak"
                android:layout_width="match_parent"
                android:layout_height="44dp"
                android:layout_marginTop="14dp"
                android:background="@drawable/bg_pill_chip"
                android:gravity="center"
                android:text="@string/set_reset_streak"
                android:textColor="@color/accent_crimson"
                android:textSize="14sp"
                android:textStyle="bold" />
        </LinearLayout>
    </LinearLayout>
</ScrollView>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_lock_overlay.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/bg_lock_screen"
    android:gravity="center"
    android:orientation="vertical"
    android:padding="24dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="@drawable/bg_glass_card"
        android:gravity="center_horizontal"
        android:orientation="vertical"
        android:padding="26dp">

        <ImageView
            android:id="@+id/ivLockedAppIcon"
            android:layout_width="76dp"
            android:layout_height="76dp"
            android:src="@mipmap/ic_launcher" />

        <TextView
            android:id="@+id/tvLockedAppName"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:textColor="@color/text_secondary"
            android:textSize="14sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tvLockTitle"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="8dp"
            android:gravity="center"
            android:text="@string/lock_title_limit"
            android:textColor="@color/accent_crimson"
            android:textSize="21sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tvLockMessage"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:background="@drawable/bg_stat_card"
            android:gravity="center"
            android:lineSpacingMultiplier="1.35"
            android:padding="16dp"
            android:text="@string/lock_abdulrahman_msg"
            android:textColor="@color/text_primary"
            android:textSize="16sp"
            android:textStyle="bold" />

        <EditText
            android:id="@+id/etUnlockPin"
            android:layout_width="match_parent"
            android:layout_height="50dp"
            android:layout_marginTop="18dp"
            android:background="@drawable/bg_pin_input"
            android:gravity="center"
            android:hint="@string/lock_pin_hint"
            android:inputType="numberPassword"
            android:textColor="@color/text_primary"
            android:textColorHint="@color/text_secondary"
            android:textSize="16sp" />

        <TextView
            android:id="@+id/btnUnlockWithPin"
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:layout_marginTop="12dp"
            android:background="@drawable/bg_btn_primary"
            android:gravity="center"
            android:text="@string/lock_btn_unlock"
            android:textColor="#04120D"
            android:textSize="15sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/btnGoHomeLock"
            android:layout_width="match_parent"
            android:layout_height="46dp"
            android:layout_marginTop="10dp"
            android:background="@drawable/bg_pill_chip"
            android:gravity="center"
            android:text="@string/lock_btn_home"
            android:textColor="@color/text_primary"
            android:textSize="14sp"
            android:textStyle="bold" />
    </LinearLayout>
</LinearLayout>
EOF
