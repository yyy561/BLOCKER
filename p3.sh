#!/usr/bin/env bash
set -e

cat << 'EOF' > app/src/main/res/drawable/ic_shield_proteccion.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path android:pathData="M54,18 L82,29 L82,53 C82,71.5 69.9,87.4 54,92 C38.1,87.4 26,71.5 26,53 L26,29 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:startX="26"
                android:startY="18"
                android:endX="82"
                android:endY="92"
                android:type="linear">
                <item android:offset="0" android:color="#38BDF8" />
                <item android:offset="1" android:color="#10B981" />
            </gradient>
        </aapt:attr>
    </path>
    <path
        android:fillColor="#0B1222"
        android:pathData="M54,24 L76,33 L76,53 C76,68.2 66.2,81.4 54,85.6 C41.8,81.4 32,68.2 32,53 L32,33 Z" />
    <path
        android:fillColor="#16223A"
        android:pathData="M54,24 L32,33 L32,53 C32,60.5 34.5,67.6 38.8,73.3 L68.5,29.9 Z" />
    <path android:pathData="M54,39 C44.2,39 36.2,44.8 33,53 C36.2,61.2 44.2,67 54,67 C63.8,67 71.8,61.2 75,53 C71.8,44.8 63.8,39 54,39 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:startX="33"
                android:startY="39"
                android:endX="75"
                android:endY="67"
                android:type="linear">
                <item android:offset="0" android:color="#38BDF8" />
                <item android:offset="1" android:color="#2DD4BF" />
            </gradient>
        </aapt:attr>
    </path>
    <path
        android:fillColor="#0B1222"
        android:pathData="M54,44.5 A8.5,8.5 0 1,0 54,61.5 A8.5,8.5 0 1,0 54,44.5 Z" />
    <path
        android:fillColor="#34D399"
        android:pathData="M52.5,56.2 L49.3,53 L50.7,51.6 L52.5,53.4 L57.3,48.6 L58.7,50 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_shield_mono.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M12,2L4,5v6.09c0,5.05 3.41,9.76 8,10.91c4.59,-1.15 8,-5.86 8,-10.91V5L12,2zM11,15.5l-3.5,-3.5l1.4,-1.4l2.1,2.1l4.6,-4.6l1.4,1.4L11,15.5z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_globe_block.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#38BDF8"
        android:pathData="M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM11,19.93c-3.95,-0.49 -7,-3.85 -7,-7.93 0,-0.62 0.08,-1.21 0.21,-1.79L9,15v1c0,1.1 0.9,2 2,2v1.93zM17.9,17.39c-0.26,-0.81 -1,-1.39 -1.9,-1.39h-1v-3c0,-0.55 -0.45,-1 -1,-1H8v-2h2c0.55,0 1,-0.45 1,-1V7h2c1.1,0 2,-0.9 2,-2v-0.41c2.93,1.19 5,4.06 5,7.41 0,2.08 -0.8,3.97 -2.1,5.39z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_eye_blur.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#2DD4BF"
        android:pathData="M12,7c2.76,0 5,2.24 5,5 0,0.65 -0.13,1.26 -0.36,1.83l2.92,2.92c1.51,-1.26 2.7,-2.89 3.43,-4.75 -1.73,-4.39 -6,-7.5 -11,-7.5 -1.4,0 -2.74,0.25 -3.98,0.7l2.16,2.16C10.74,7.13 11.35,7 12,7zM2,4.27l2.28,2.28 0.46,0.46C3.08,8.3 1.78,10.02 1,12c1.73,4.39 6,7.5 11,7.5 1.55,0 3.03,-0.3 4.38,-0.84l0.42,0.42L19.73,22 21,20.73 3.27,3 2,4.27zM7.53,9.8l1.55,1.55c-0.05,0.21 -0.08,0.43 -0.08,0.65 0,1.66 1.34,3 3,3 0.22,0 0.44,-0.03 0.65,-0.08l1.55,1.55c-0.67,0.33 -1.41,0.53 -2.2,0.53 -2.76,0 -5,-2.24 -5,-5 0,-0.79 0.2,-1.53 0.53,-2.2z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_lock_guard.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#10B981"
        android:pathData="M18,8h-1V6c0,-2.76 -2.24,-5 -5,-5S7,3.24 7,6v2H6c-1.1,0 -2,0.9 -2,2v10c0,1.1 0.9,2 2,2h12c1.1,0 2,-0.9 2,-2V10c0,-1.1 -0.9,-2 -2,-2zM12,17c-1.1,0 -2,-0.9 -2,-2s0.9,-2 2,-2 2,0.9 2,2 -0.9,2 -2,2zM15.1,8H8.9V6c0,-1.71 1.39,-3.1 3.1,-3.1 1.71,0 3.1,1.39 3.1,3.1v2z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_settings.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="22dp"
    android:height="22dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#E2E8F0"
        android:pathData="M19.14,12.94c0.04,-0.3 0.06,-0.61 0.06,-0.94 0,-0.32 -0.02,-0.64 -0.07,-0.94l2.03,-1.58c0.18,-0.14 0.23,-0.41 0.12,-0.61l-1.92,-3.32c-0.12,-0.22 -0.37,-0.29 -0.59,-0.22l-2.39,0.96c-0.5,-0.38 -1.03,-0.7 -1.62,-0.94L14.4,2.81c-0.04,-0.24 -0.24,-0.41 -0.48,-0.41h-3.84c-0.24,0 -0.43,0.17 -0.47,0.41L9.25,5.35C8.66,5.59 8.12,5.92 7.63,6.29L5.24,5.33c-0.22,-0.08 -0.47,0 -0.59,0.22L2.74,8.87C2.62,9.08 2.66,9.34 2.86,9.48l2.03,1.58C4.84,11.36 4.8,11.69 4.8,12s0.02,0.64 0.07,0.94l-2.03,1.58c-0.18,0.14 -0.23,0.41 -0.12,0.61l1.92,3.32c0.12,0.22 0.37,0.29 0.59,0.22l2.39,-0.96c0.5,0.38 1.03,0.7 1.62,0.94l0.36,2.54c0.05,0.24 0.24,0.41 0.48,0.41h3.84c0.24,0 0.44,-0.17 0.47,-0.41l0.36,-2.54c0.59,-0.24 1.13,-0.56 1.62,-0.94l2.39,0.96c0.22,0.08 0.47,0 0.59,-0.22l1.92,-3.32c0.12,-0.22 0.07,-0.47 -0.12,-0.61l-2.01,-1.58zM12,15.6c-1.98,0 -3.6,-1.62 -3.6,-3.6s1.62,-3.6 3.6,-3.6 3.6,1.62 3.6,3.6 -1.62,3.6 -3.6,3.6z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_card_rounded.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#111827" />
    <corners android:radius="22dp" />
    <stroke android:width="1dp" android:color="#1F2A3E" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_hero_card.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="135"
        android:startColor="#0F1C36"
        android:centerColor="#0E172B"
        android:endColor="#0A1E24" />
    <corners android:radius="26dp" />
    <stroke android:width="1.5dp" android:color="#283C5F" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_stat_mini.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#162238" />
    <corners android:radius="16dp" />
    <stroke android:width="1dp" android:color="#24344F" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_button_gradient.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <gradient
        android:angle="0"
        android:startColor="#0EA5E9"
        android:endColor="#10B981" />
    <corners android:radius="14dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_outline.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#172033" />
    <corners android:radius="20dp" />
    <stroke android:width="1dp" android:color="#2A3A57" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_badge_active.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#1E10B981" />
    <corners android:radius="20dp" />
    <stroke android:width="1dp" android:color="#4D10B981" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_badge_inactive.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="#1EF59E0B" />
    <corners android:radius="20dp" />
    <stroke android:width="1dp" android:color="#4DF59E0B" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_icon_circle.xml
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="oval">
    <solid android:color="#17253D" />
    <stroke android:width="1dp" android:color="#273C61" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_shield_proteccion" />
</adaptive-icon>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_shield_proteccion" />
</adaptive-icon>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v33/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_shield_proteccion" />
    <monochrome android:drawable="@drawable/ic_shield_mono" />
</adaptive-icon>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v33/ic_launcher_round.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_shield_proteccion" />
    <monochrome android:drawable="@drawable/ic_shield_mono" />
</adaptive-icon>
EOF

cat << 'EOF' > app/src/main/res/values/ic_launcher_background.xml
<resources>
    <color name="ic_launcher_background">#070D1C</color>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/colors.xml
<resources>
    <color name="bg_primary">#070B14</color>
    <color name="card_surface">#111827</color>
    <color name="accent_cyan">#38BDF8</color>
    <color name="accent_emerald">#10B981</color>
    <color name="accent_amber">#FBBF24</color>
    <color name="text_primary">#F8FAFC</color>
    <color name="text_secondary">#94A3B8</color>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/themes.xml
<resources>
    <style name="Theme.Proteccion" parent="Theme.Material3.Dark.NoActionBar">
        <item name="colorPrimary">@color/accent_cyan</item>
        <item name="colorSecondary">@color/accent_emerald</item>
        <item name="android:windowBackground">@color/bg_primary</item>
        <item name="android:statusBarColor">@color/bg_primary</item>
        <item name="android:navigationBarColor">@color/bg_primary</item>
    </style>
</resources>
EOF

cat << 'EOF' > app/src/main/res/xml/accessibility_service_config.xml
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged|typeWindowContentChanged|typeViewScrolled"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagRetrieveInteractiveWindows|flagReportViewIds|flagIncludeNotImportantViews"
    android:canRetrieveWindowContent="true"
    android:canTakeScreenshot="true"
    android:description="@string/accessibility_service_desc"
    android:notificationTimeout="150" />
EOF

cat << 'EOF' > app/src/main/res/xml/device_admin_receiver.xml
<?xml version="1.0" encoding="utf-8"?>
<device-admin xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-policies>
        <force-lock />
    </uses-policies>
</device-admin>
EOF

cat << 'EOF' > app/src/main/res/xml/locales_config.xml
<?xml version="1.0" encoding="utf-8"?>
<locale-config xmlns:android="http://schemas.android.com/apk/res/android">
    <locale android:name="ar-EG" />
    <locale android:name="en" />
</locale-config>
EOF

cat << 'EOF' > app/src/main/res/values/strings.xml
<resources>
    <string name="app_name">Proteccion</string>
    <string name="subtitle_header">درع أمان ذكي ضد المواقع والمحتوى الإباحي</string>

    <string name="shield_max">الحماية القصوى شغالة تمام 🛡️</string>
    <string name="shield_partial">الحماية شغالة جزئيًا — كمّل باقي الخطوات</string>
    <string name="shield_off">الحماية متوقفة حاليًا — فعّل الدرع</string>
    <string name="shield_strength_label">مستوى الأمان الحالي</string>

    <string name="stat_blocked">مواقع اتقفلت</string>
    <string name="stat_blurred">صور اتعملها بلور</string>

    <string name="card_vpn_title">1. حظر المواقع الإباحية (كل المتصفحات)</string>
    <string name="card_vpn_desc">بيقفل المواقع الإباحية وبيمنع التحايل عبر الـ DNS</string>

    <string name="card_acc_title">2. البلور التلقائي وحماية تطبيق X</string>
    <string name="card_acc_desc">بلور ذكي على الصور الإيحائية فقط بدون صور الرجال العادية</string>

    <string name="card_admin_title">3. الحماية من المسح (Anti-Uninstall)</string>
    <string name="card_admin_desc">بيمنع حذف التطبيق بسهولة وبيقفل التلاعب في الإعدادات</string>

    <string name="status_active">شغال</string>
    <string name="status_inactive">متوقف</string>

    <string name="btn_activate">تفعيل</string>
    <string name="btn_stop">إيقاف</string>
    <string name="btn_manage">إدارة</string>
    <string name="btn_disable">تعطيل</string>
    <string name="btn_settings">الإعدادات المتقدمة والتحكم</string>

    <string name="oppo_tip_banner">💡 نصيحة OPPO Android 14: لو خيار إمكانية الوصول مقفول، افتح معلومات التطبيق ثم الثلاث نقط فوق ثم السماح بالإعدادات المقيدة</string>
    <string name="oppo_restricted_hint">في أندرويد 14: افتح معلومات التطبيق ثم الثلاث نقط فوق ثم السماح بالإعدادات المقيدة</string>
    <string name="vpn_permission_denied">لازم توافق على إذن الـ VPN عشان الحظر يشتغل</string>

    <string name="accessibility_service_label">Proteccion - البلور التلقائي والحماية</string>
    <string name="accessibility_service_desc">مطلوب لاكتشاف الصور الإيحائية داخل التطبيقات وتطبيق X وعمل بلور فوقها، ومنع تعطيل الحماية.</string>

    <string name="device_admin_label">حماية Proteccion من الإزالة</string>
    <string name="admin_explanation">تفعيل الصلاحية دي بيمنع أي حد يمسح التطبيق من الموبايل بسهولة.</string>
    <string name="admin_disable_warning">تحذير: تعطيل الصلاحية دي هيسمح بمسح تطبيق Proteccion وإلغاء الحماية.</string>

    <string name="notification_channel_name">خدمة حماية Proteccion</string>
    <string name="notification_channel_desc">إشعار مستمر لتشغيل حظر المواقع الإباحية</string>
    <string name="vpn_notif_title">Proteccion شغال</string>
    <string name="vpn_notif_desc">حظر المواقع الإباحية ومنع التجاوز مفعّل</string>

    <string name="blur_overlay_badge">🔒 محتوى محجوب</string>

    <string name="settings_title">الإعدادات المتقدمة</string>
    <string name="sec_blur_title">البلور التلقائي وتطبيق X</string>
    <string name="opt_auto_blur">تفعيل البلور التلقائي بالذكاء الاصطناعي</string>
    <string name="opt_x_strict">فلترة صارمة لتطبيق X (إخفاء المنشورات الحساسة)</string>
    <string name="lbl_sensitivity">مستوى حساسية البلور:</string>
    <string name="sens_normal">عادي (متوازن)</string>
    <string name="sens_strict">عالي (مُوصى به)</string>
    <string name="sens_max">أقصى حماية</string>

    <string name="sec_dns_title">إعدادات حظر المواقع</string>
    <string name="opt_anti_bypass">منع التحايل عبر DNS المشفر (DoH)</string>
    <string name="lbl_dns_provider">مزود الفلترة العائلي:</string>
    <string name="dns_cloudflare">Cloudflare Family (1.1.1.3)</string>
    <string name="dns_adguard">AdGuard Family (94.140.14.15)</string>
    <string name="hint_custom_domain">اكتب موقع لحظره (مثال: example.com)</string>
    <string name="btn_add_domain">إضافة لقائمة الحظر</string>
    <string name="custom_domains_count">المواقع المخصصة المحظورة: %1$d</string>
    <string name="domain_added">تمت إضافة الموقع لقائمة الحظر</string>
    <string name="domain_invalid">اكتب اسم موقع صح</string>

    <string name="sec_security_title">الأمان واللغة</string>
    <string name="opt_anti_tamper">منع فتح إعدادات حذف التطبيق بدون PIN</string>
    <string name="btn_set_pin">تعيين / تغيير الرقم السري (PIN)</string>
    <string name="lbl_language">لغة التطبيق:</string>
    <string name="lang_ar">المصرية (افتراضي)</string>
    <string name="lang_en">English</string>

    <string name="pin_dialog_title">اكتب الرقم السري (PIN)</string>
    <string name="set_pin_title">اعمل رقم سري جديد (4 أرقام على الأقل)</string>
    <string name="hint_pin">الرقم السري</string>
    <string name="ok">تأكيد</string>
    <string name="save">حفظ</string>
    <string name="cancel">إلغاء</string>
    <string name="pin_wrong">الرقم السري غلط!</string>
    <string name="pin_saved">تم حفظ الرقم السري بنجاح</string>
    <string name="pin_too_short">لازم يكون 4 أرقام أو أكتر</string>
    <string name="temp_unlock_granted">تم فتح الإعدادات مؤقتًا لمدة دقيقتين</string>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values-en/strings.xml
<resources>
    <string name="app_name">Proteccion</string>
    <string name="subtitle_header">Smart shield against adult sites &amp; media</string>

    <string name="shield_max">Maximum Protection Active 🛡️</string>
    <string name="shield_partial">Partial Protection — Complete steps</string>
    <string name="shield_off">Protection Off — Activate Shield</string>
    <string name="shield_strength_label">Security Strength</string>

    <string name="stat_blocked">Sites Blocked</string>
    <string name="stat_blurred">Media Blurred</string>

    <string name="card_vpn_title">1. Porn Website Blocker (All Browsers)</string>
    <string name="card_vpn_desc">Blocks adult sites and DNS bypass attempts system-wide</string>

    <string name="card_acc_title">2. Auto-Blur &amp; X App Guard</string>
    <string name="card_acc_desc">Blurs suggestive media only, keeping normal male photos clear</string>

    <string name="card_admin_title">3. Anti-Uninstall Guard</string>
    <string name="card_admin_desc">Prevents casual uninstallation and blocks settings tampering</string>

    <string name="status_active">Active</string>
    <string name="status_inactive">Inactive</string>

    <string name="btn_activate">Enable</string>
    <string name="btn_stop">Stop</string>
    <string name="btn_manage">Manage</string>
    <string name="btn_disable">Disable</string>
    <string name="btn_settings">Advanced Settings</string>

    <string name="oppo_tip_banner">💡 OPPO Android 14 tip: If Accessibility is greyed out, open App Info, tap 3 dots top-right, then Allow restricted settings</string>
    <string name="oppo_restricted_hint">Android 14: App Info, 3 dots top-right, Allow restricted settings</string>
    <string name="vpn_permission_denied">VPN permission is required for website blocking</string>

    <string name="accessibility_service_label">Proteccion - Auto-Blur &amp; Guard</string>
    <string name="accessibility_service_desc">Needed to detect and blur sensitive media inside apps like X and guard settings.</string>

    <string name="device_admin_label">Proteccion Uninstall Guard</string>
    <string name="admin_explanation">Prevents unauthorized uninstallation of Proteccion.</string>
    <string name="admin_disable_warning">Warning: Disabling this allows Proteccion to be uninstalled.</string>

    <string name="notification_channel_name">Proteccion Protection Service</string>
    <string name="notification_channel_desc">Persistent notification for DNS adult blocking</string>
    <string name="vpn_notif_title">Proteccion Active</string>
    <string name="vpn_notif_desc">Adult website &amp; anti-bypass filtering enabled</string>

    <string name="blur_overlay_badge">🔒 Content Blurred</string>

    <string name="settings_title">Advanced Settings</string>
    <string name="sec_blur_title">Auto-Blur &amp; X App</string>
    <string name="opt_auto_blur">Enable AI Auto-Blur</string>
    <string name="opt_x_strict">X Strict Filter (Hide sensitive flagged posts)</string>
    <string name="lbl_sensitivity">Blur Sensitivity:</string>
    <string name="sens_normal">Normal (Balanced)</string>
    <string name="sens_strict">High (Recommended)</string>
    <string name="sens_max">Maximum</string>

    <string name="sec_dns_title">Website Blocking</string>
    <string name="opt_anti_bypass">Block Encrypted DNS Bypass (DoH)</string>
    <string name="lbl_dns_provider">Family DNS Upstream:</string>
    <string name="dns_cloudflare">Cloudflare Family (1.1.1.3)</string>
    <string name="dns_adguard">AdGuard Family (94.140.14.15)</string>
    <string name="hint_custom_domain">Domain to block (e.g. example.com)</string>
    <string name="btn_add_domain">Add to Blocklist</string>
    <string name="custom_domains_count">Custom blocked domains: %1$d</string>
    <string name="domain_added">Domain added to blocklist</string>
    <string name="domain_invalid">Enter a valid domain</string>

    <string name="sec_security_title">Security &amp; Language</string>
    <string name="opt_anti_tamper">Lock uninstall/admin settings with PIN</string>
    <string name="btn_set_pin">Set / Change PIN</string>
    <string name="lbl_language">App Language:</string>
    <string name="lang_ar">Egyptian Arabic</string>
    <string name="lang_en">English</string>

    <string name="pin_dialog_title">Enter PIN</string>
    <string name="set_pin_title">Set New PIN (min 4 digits)</string>
    <string name="hint_pin">PIN Code</string>
    <string name="ok">Confirm</string>
    <string name="save">Save</string>
    <string name="cancel">Cancel</string>
    <string name="pin_wrong">Incorrect PIN!</string>
    <string name="pin_saved">PIN saved successfully</string>
    <string name="pin_too_short">PIN must be at least 4 digits</string>
    <string name="temp_unlock_granted">Settings unlocked for 2 minutes</string>
</resources>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg_primary"
    android:fillViewport="true">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:padding="18dp">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingBottom="16dp">

            <ImageView
                android:layout_width="48dp"
                android:layout_height="48dp"
                android:src="@drawable/ic_shield_proteccion" />

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_weight="1"
                android:orientation="vertical"
                android:paddingStart="12dp"
                android:paddingEnd="8dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="@string/app_name"
                    android:textColor="@color/text_primary"
                    android:textSize="22sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="@string/subtitle_header"
                    android:textColor="@color/text_secondary"
                    android:textSize="12sp" />
            </LinearLayout>

            <TextView
                android:id="@+id/btnQuickLang"
                android:layout_width="wrap_content"
                android:layout_height="36dp"
                android:background="@drawable/bg_pill_outline"
                android:gravity="center"
                android:paddingStart="14dp"
                android:paddingEnd="14dp"
                android:text="EN"
                android:textColor="@color/accent_cyan"
                android:textSize="12sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:background="@drawable/bg_hero_card"
            android:orientation="vertical"
            android:padding="18dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:text="@string/shield_strength_label"
                    android:textColor="@color/text_secondary"
                    android:textSize="12sp" />

                <TextView
                    android:id="@+id/tvShieldPercent"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:text="0%"
                    android:textColor="@color/accent_emerald"
                    android:textSize="15sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <TextView
                android:id="@+id/tvOverallShield"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:text="@string/shield_off"
                android:textColor="@color/text_primary"
                android:textSize="17sp"
                android:textStyle="bold" />

            <com.google.android.material.progressindicator.LinearProgressIndicator
                android:id="@+id/progressShield"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:max="100"
                app:indicatorColor="@color/accent_emerald"
                app:trackColor="#1E293B"
                app:trackCornerRadius="8dp"
                app:trackThickness="8dp" />

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="16dp"
                android:orientation="horizontal">

                <LinearLayout
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginEnd="6dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_stat_mini"
                    android:orientation="vertical"
                    android:padding="12dp">

                    <TextView
                        android:id="@+id/tvBlockedCounter"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="0"
                        android:textColor="@color/accent_cyan"
                        android:textSize="22sp"
                        android:textStyle="bold" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/stat_blocked"
                        android:textColor="@color/text_secondary"
                        android:textSize="12sp" />
                </LinearLayout>

                <LinearLayout
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="6dp"
                    android:layout_weight="1"
                    android:background="@drawable/bg_stat_mini"
                    android:orientation="vertical"
                    android:padding="12dp">

                    <TextView
                        android:id="@+id/tvBlurredCounter"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="0"
                        android:textColor="@color/accent_emerald"
                        android:textSize="22sp"
                        android:textStyle="bold" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/stat_blurred"
                        android:textColor="@color/text_secondary"
                        android:textSize="12sp" />
                </LinearLayout>
            </LinearLayout>
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:background="@drawable/bg_card_rounded"
            android:orientation="vertical"
            android:padding="16dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <ImageView
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:background="@drawable/bg_icon_circle"
                    android:padding="9dp"
                    android:src="@drawable/ic_globe_block" />

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:paddingStart="12dp"
                    android:paddingEnd="8dp"
                    android:text="@string/card_vpn_title"
                    android:textColor="@color/text_primary"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/tvVpnStatus"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_badge_inactive"
                    android:paddingStart="12dp"
                    android:paddingTop="4dp"
                    android:paddingEnd="12dp"
                    android:paddingBottom="4dp"
                    android:text="@string/status_inactive"
                    android:textColor="@color/accent_amber"
                    android:textSize="11sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:text="@string/card_vpn_desc"
                android:textColor="@color/text_secondary"
                android:textSize="13sp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnToggleVpn"
                android:layout_width="match_parent"
                android:layout_height="46dp"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_button_gradient"
                android:text="@string/btn_activate"
                android:textColor="#FFFFFF"
                android:textStyle="bold"
                app:backgroundTint="@null" />
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:background="@drawable/bg_card_rounded"
            android:orientation="vertical"
            android:padding="16dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <ImageView
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:background="@drawable/bg_icon_circle"
                    android:padding="9dp"
                    android:src="@drawable/ic_eye_blur" />

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:paddingStart="12dp"
                    android:paddingEnd="8dp"
                    android:text="@string/card_acc_title"
                    android:textColor="@color/text_primary"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/tvAccStatus"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_badge_inactive"
                    android:paddingStart="12dp"
                    android:paddingTop="4dp"
                    android:paddingEnd="12dp"
                    android:paddingBottom="4dp"
                    android:text="@string/status_inactive"
                    android:textColor="@color/accent_amber"
                    android:textSize="11sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:text="@string/card_acc_desc"
                android:textColor="@color/text_secondary"
                android:textSize="13sp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnEnableAccessibility"
                android:layout_width="match_parent"
                android:layout_height="46dp"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_button_gradient"
                android:text="@string/btn_activate"
                android:textColor="#FFFFFF"
                android:textStyle="bold"
                app:backgroundTint="@null" />
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:background="@drawable/bg_card_rounded"
            android:orientation="vertical"
            android:padding="16dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <ImageView
                    android:layout_width="40dp"
                    android:layout_height="40dp"
                    android:background="@drawable/bg_icon_circle"
                    android:padding="9dp"
                    android:src="@drawable/ic_lock_guard" />

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_weight="1"
                    android:paddingStart="12dp"
                    android:paddingEnd="8dp"
                    android:text="@string/card_admin_title"
                    android:textColor="@color/text_primary"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/tvAdminStatus"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_badge_inactive"
                    android:paddingStart="12dp"
                    android:paddingTop="4dp"
                    android:paddingEnd="12dp"
                    android:paddingBottom="4dp"
                    android:text="@string/status_inactive"
                    android:textColor="@color/accent_amber"
                    android:textSize="11sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <TextView
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="10dp"
                android:text="@string/card_admin_desc"
                android:textColor="@color/text_secondary"
                android:textSize="13sp" />

            <com.google.android.material.button.MaterialButton
                android:id="@+id/btnEnableAdmin"
                android:layout_width="match_parent"
                android:layout_height="46dp"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_button_gradient"
                android:text="@string/btn_activate"
                android:textColor="#FFFFFF"
                android:textStyle="bold"
                app:backgroundTint="@null" />
        </LinearLayout>

        <com.google.android.material.button.MaterialButton
            android:id="@+id/btnOpenSettings"
            style="@style/Widget.Material3.Button.OutlinedButton"
            android:layout_width="match_parent"
            android:layout_height="50dp"
            android:layout_marginTop="16dp"
            android:text="@string/btn_settings"
            android:textColor="@color/text_primary"
            app:cornerRadius="14dp"
            app:icon="@drawable/ic_settings"
            app:iconGravity="textStart"
            app:iconTint="@color/accent_cyan"
            app:strokeColor="#2B3D5E" />

        <TextView
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="14dp"
            android:background="@drawable/bg_stat_mini"
            android:padding="12dp"
            android:text="@string/oppo_tip_banner"
            android:textColor="@color/text_secondary"
            android:textSize="11.5sp" />

    </LinearLayout>
</ScrollView>
EOF

cat << 'EOF' > app/src/main/res/layout/activity_settings.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/bg_primary"
    android:orientation="vertical">

    <com.google.android.material.appbar.MaterialToolbar
        android:id="@+id/toolbar"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="#0B1120"
        app:navigationIconTint="@color/text_primary"
        app:title="@string/settings_title"
        app:titleTextColor="@color/text_primary" />

    <ScrollView
        android:layout_width="match_parent"
        android:layout_height="match_parent">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:padding="16dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="@drawable/bg_card_rounded"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:text="@string/sec_blur_title"
                    android:textColor="@color/accent_cyan"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <com.google.android.material.materialswitch.MaterialSwitch
                    android:id="@+id/switchAutoBlur"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:text="@string/opt_auto_blur"
                    android:textColor="@color/text_primary" />

                <com.google.android.material.materialswitch.MaterialSwitch
                    android:id="@+id/switchXStrict"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:text="@string/opt_x_strict"
                    android:textColor="@color/text_primary" />

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:text="@string/lbl_sensitivity"
                    android:textColor="@color/text_secondary"
                    android:textSize="13sp" />

                <RadioGroup
                    android:id="@+id/rgSensitivity"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp">
                    <RadioButton
                        android:id="@+id/rbNormal"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/sens_normal"
                        android:textColor="@color/text_primary" />
                    <RadioButton
                        android:id="@+id/rbStrict"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/sens_strict"
                        android:textColor="@color/text_primary" />
                    <RadioButton
                        android:id="@+id/rbMax"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/sens_max"
                        android:textColor="@color/text_primary" />
                </RadioGroup>
            </LinearLayout>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                android:background="@drawable/bg_card_rounded"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:text="@string/sec_dns_title"
                    android:textColor="@color/accent_cyan"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <com.google.android.material.materialswitch.MaterialSwitch
                    android:id="@+id/switchAntiBypass"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:text="@string/opt_anti_bypass"
                    android:textColor="@color/text_primary" />

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="8dp"
                    android:text="@string/lbl_dns_provider"
                    android:textColor="@color/text_secondary"
                    android:textSize="13sp" />

                <RadioGroup
                    android:id="@+id/rgDnsProvider"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp">
                    <RadioButton
                        android:id="@+id/rbDnsCloudflare"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/dns_cloudflare"
                        android:textColor="@color/text_primary" />
                    <RadioButton
                        android:id="@+id/rbDnsAdguard"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/dns_adguard"
                        android:textColor="@color/text_primary" />
                </RadioGroup>

                <EditText
                    android:id="@+id/etCustomDomain"
                    android:layout_width="match_parent"
                    android:layout_height="48dp"
                    android:layout_marginTop="10dp"
                    android:background="@drawable/bg_stat_mini"
                    android:hint="@string/hint_custom_domain"
                    android:inputType="textUri"
                    android:paddingStart="14dp"
                    android:paddingEnd="14dp"
                    android:textColor="@color/text_primary"
                    android:textColorHint="@color/text_secondary"
                    android:textSize="14sp" />

                <TextView
                    android:id="@+id/tvCustomDomainsCount"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="6dp"
                    android:textColor="@color/text_secondary"
                    android:textSize="12sp" />

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/btnAddDomain"
                    android:layout_width="match_parent"
                    android:layout_height="46dp"
                    android:layout_marginTop="8dp"
                    android:background="@drawable/bg_button_gradient"
                    android:text="@string/btn_add_domain"
                    android:textColor="#FFFFFF"
                    android:textStyle="bold"
                    app:backgroundTint="@null" />
            </LinearLayout>

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                android:background="@drawable/bg_card_rounded"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:text="@string/sec_security_title"
                    android:textColor="@color/accent_cyan"
                    android:textSize="15sp"
                    android:textStyle="bold" />

                <com.google.android.material.materialswitch.MaterialSwitch
                    android:id="@+id/switchAntiTamper"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:text="@string/opt_anti_tamper"
                    android:textColor="@color/text_primary" />

                <com.google.android.material.button.MaterialButton
                    android:id="@+id/btnSetPin"
                    style="@style/Widget.Material3.Button.OutlinedButton"
                    android:layout_width="match_parent"
                    android:layout_height="46dp"
                    android:layout_marginTop="8dp"
                    android:text="@string/btn_set_pin"
                    android:textColor="@color/accent_cyan"
                    app:cornerRadius="12dp"
                    app:strokeColor="#2B3D5E" />

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="14dp"
                    android:text="@string/lbl_language"
                    android:textColor="@color/text_secondary"
                    android:textSize="13sp" />

                <RadioGroup
                    android:id="@+id/rgLanguage"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp">
                    <RadioButton
                        android:id="@+id/rbLangAr"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/lang_ar"
                        android:textColor="@color/text_primary" />
                    <RadioButton
                        android:id="@+id/rbLangEn"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="@string/lang_en"
                        android:textColor="@color/text_primary" />
                </RadioGroup>
            </LinearLayout>

        </LinearLayout>
    </ScrollView>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_pin.xml
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:padding="20dp">

    <com.google.android.material.textfield.TextInputLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:hint="@string/hint_pin"
        app:endIconMode="password_toggle">

        <com.google.android.material.textfield.TextInputEditText
            android:id="@+id/etPinInput"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:inputType="numberPassword"
            android:maxLength="10" />
    </com.google.android.material.textfield.TextInputLayout>
</FrameLayout>
EOF
