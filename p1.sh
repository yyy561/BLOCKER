#!/usr/bin/env bash
set -e

mkdir -p app/src/main/java/com/blocker/app
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/font
mkdir -p app/src/main/res/mipmap-anydpi-v26
mkdir -p app/src/main/res/mipmap-anydpi-v33
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/values-en
mkdir -p app/src/main/res/xml
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/assets
mkdir -p .github/workflows

cat << 'EOF' > settings.gradle.kts
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "Blocker"
include(":app")
EOF

cat << 'EOF' > build.gradle.kts
plugins {
    id("com.android.application") version "8.7.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.25" apply false
}
EOF

cat << 'EOF' > gradle.properties
org.gradle.jvmargs=-Xmx2560m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

cat << 'EOF' > app/proguard-rules.pro
-keep class org.tensorflow.lite.** { *; }
-keep class com.google.mlkit.** { *; }
EOF

cat << 'EOF' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.blocker.app"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.blocker.app"
        minSdk = 26
        targetSdk = 34
        versionCode = 4
        versionName = "4.0.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildFeatures {
        viewBinding = true
    }

    androidResources {
        noCompress += "tflite"
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.1.4")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.6")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1")
    implementation("org.tensorflow:tensorflow-lite:2.16.1")
    implementation("com.google.mlkit:face-detection:16.1.7")
}
EOF

cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_SPECIAL_USE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PROJECTION" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
    <uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" />
    <uses-permission android:name="android.permission.PACKAGE_USAGE_STATS"
        tools:ignore="ProtectedPermissions" />
    <uses-permission android:name="android.permission.QUERY_ALL_PACKAGES"
        tools:ignore="QueryAllPackagesPermission" />

    <application
        android:name=".BlockerApp"
        android:allowBackup="false"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:localeConfig="@xml/locales_config"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:supportsRtl="true"
        android:theme="@style/Theme.Blocker"
        tools:targetApi="34">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTask">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <activity
            android:name=".AppBlockerActivity"
            android:exported="false"
            android:parentActivityName=".MainActivity" />

        <activity
            android:name=".LimitsActivity"
            android:exported="false"
            android:parentActivityName=".MainActivity" />

        <activity
            android:name=".SettingsActivity"
            android:exported="false"
            android:parentActivityName=".MainActivity" />

        <activity
            android:name=".LockOverlayActivity"
            android:exported="false"
            android:excludeFromRecents="true"
            android:launchMode="singleInstance"
            android:theme="@style/Theme.Blocker.Lock" />

        <service
            android:name=".BlockerVpnService"
            android:exported="false"
            android:foregroundServiceType="specialUse"
            android:permission="android.permission.BIND_VPN_SERVICE">
            <intent-filter>
                <action android:name="android.net.VpnService" />
            </intent-filter>
            <property
                android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
                android:value="Local DNS filtering VPN for blocking adult websites" />
        </service>

        <service
            android:name=".BlockerScreenGuardService"
            android:exported="false"
            android:foregroundServiceType="mediaProjection" />

        <service
            android:name=".BlockerAccessibilityService"
            android:exported="false"
            android:label="@string/accessibility_service_label"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService" />
            </intent-filter>
            <meta-data
                android:name="android.accessibilityservice"
                android:resource="@xml/accessibility_service_config" />
        </service>

        <receiver
            android:name=".BlockerAdminReceiver"
            android:exported="true"
            android:label="@string/device_admin_label"
            android:permission="android.permission.BIND_DEVICE_ADMIN">
            <meta-data
                android:name="android.app.device_admin"
                android:resource="@xml/device_admin_receiver" />
            <intent-filter>
                <action android:name="android.app.action.DEVICE_ADMIN_ENABLED" />
                <action android:name="android.app.action.DEVICE_ADMIN_DISABLE_REQUESTED" />
            </intent-filter>
        </receiver>

        <receiver
            android:name=".BootReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.LOCKED_BOOT_COMPLETED" />
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
            </intent-filter>
        </receiver>

    </application>
</manifest>
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlockerApp.kt
package com.blocker.app

import android.app.Activity
import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat

class BlockerApp : Application() {

    companion object {
        const val CHANNEL_VPN_ID = "blocker_vpn_channel"
        const val CHANNEL_GUARD_ID = "blocker_screen_guard_channel"

        @Volatile
        var isOwnAppForeground: Boolean = false
            private set
    }

    private var resumedActivities = 0

    override fun onCreate() {
        super.onCreate()
        val prefs = PrefsManager(this)
        prefs.ensureStreakInitialized()
        AppCompatDelegate.setApplicationLocales(
            LocaleListCompat.forLanguageTags(prefs.languageCode)
        )
        createNotificationChannels()

        registerActivityLifecycleCallbacks(object : ActivityLifecycleCallbacks {
            override fun onActivityCreated(a: Activity, b: Bundle?) {}
            override fun onActivityStarted(a: Activity) {}
            override fun onActivityResumed(a: Activity) {
                resumedActivities++
                isOwnAppForeground = resumedActivities > 0
            }
            override fun onActivityPaused(a: Activity) {
                resumedActivities = (resumedActivities - 1).coerceAtLeast(0)
                isOwnAppForeground = resumedActivities > 0
            }
            override fun onActivityStopped(a: Activity) {}
            override fun onActivitySaveInstanceState(a: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(a: Activity) {}
        })
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NotificationManager::class.java)
            val vpnChannel = NotificationChannel(
                CHANNEL_VPN_ID,
                getString(R.string.notification_channel_name),
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = getString(R.string.notification_channel_desc)
                setShowBadge(false)
            }
            val guardChannel = NotificationChannel(
                CHANNEL_GUARD_ID,
                getString(R.string.guard_channel_name),
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = getString(R.string.guard_channel_desc)
                setShowBadge(false)
            }
            manager.createNotificationChannel(vpnChannel)
            manager.createNotificationChannel(guardChannel)
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/PrefsManager.kt
package com.blocker.app

import android.content.Context
import android.content.SharedPreferences
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

class PrefsManager(context: Context) {

    private val prefs: SharedPreferences =
        context.getSharedPreferences("blocker_v3_prefs", Context.MODE_PRIVATE)

    var isVpnProtectionEnabled: Boolean
        get() = prefs.getBoolean("vpn_enabled", false)
        set(value) = prefs.edit().putBoolean("vpn_enabled", value).apply()

    var isFemaleBlurEnabled: Boolean
        get() = prefs.getBoolean("female_blur_enabled", true)
        set(value) = prefs.edit().putBoolean("female_blur_enabled", value).apply()

    var isNsfwBlurEnabled: Boolean
        get() = prefs.getBoolean("nsfw_blur_enabled", true)
        set(value) = prefs.edit().putBoolean("nsfw_blur_enabled", value).apply()

    var isSolidBlackCover: Boolean
        get() = blurStyle == 0
        set(value) {
            blurStyle = if (value) 0 else 1
        }

    // 0 = Solid Black 100%, 1 = Heavy Obsidian Blur, 2 = Dark Mosaic Grid, 3 = Opal Shield Card
    var blurStyle: Int
        get() = prefs.getInt("blur_style", 0)
        set(value) = prefs.edit().putInt("blur_style", value.coerceIn(0, 3)).apply()

    var isSearchGuardEnabled: Boolean
        get() = prefs.getBoolean("search_guard_enabled", true)
        set(value) = prefs.edit().putBoolean("search_guard_enabled", value).apply()

    var isKickOnExplicitEnabled: Boolean
        get() = prefs.getBoolean("kick_on_explicit", true)
        set(value) = prefs.edit().putBoolean("kick_on_explicit", value).apply()

    var isAntiBypassDnsEnabled: Boolean
        get() = prefs.getBoolean("anti_bypass_dns", true)
        set(value) = prefs.edit().putBoolean("anti_bypass_dns", value).apply()

    var isAntiTamperEnabled: Boolean
        get() = prefs.getBoolean("anti_tamper_enabled", true)
        set(value) = prefs.edit().putBoolean("anti_tamper_enabled", value).apply()

    var isStrictLockMode: Boolean
        get() = prefs.getBoolean("strict_lock_mode", false)
        set(value) = prefs.edit().putBoolean("strict_lock_mode", value).apply()

    var isFloatingTimerEnabled: Boolean
        get() = prefs.getBoolean("floating_timer_enabled", true)
        set(value) = prefs.edit().putBoolean("floating_timer_enabled", value).apply()

    // 0 = Normal, 1 = High, 2 = Maximum
    var blurSensitivity: Int
        get() = prefs.getInt("blur_sensitivity", 2)
        set(value) = prefs.edit().putInt("blur_sensitivity", value).apply()

    var upstreamDns: String
        get() = prefs.getString("upstream_dns", "1.1.1.3") ?: "1.1.1.3"
        set(value) = prefs.edit().putString("upstream_dns", value).apply()

    var languageCode: String
        get() = prefs.getString("language_code", "ar-EG") ?: "ar-EG"
        set(value) = prefs.edit().putString("language_code", value).apply()

    var blockedCount: Long
        get() = prefs.getLong("blocked_count", 0L)
        set(value) = prefs.edit().putLong("blocked_count", value).apply()

    var blurredCount: Long
        get() = prefs.getLong("blurred_count", 0L)
        set(value) = prefs.edit().putLong("blurred_count", value).apply()

    var blockedSearchesCount: Long
        get() = prefs.getLong("blocked_searches_count", 0L)
        set(value) = prefs.edit().putLong("blocked_searches_count", value).apply()

    var pornKickCount: Long
        get() = prefs.getLong("porn_kick_count", 0L)
        set(value) = prefs.edit().putLong("porn_kick_count", value).apply()

    var streakStartMillis: Long
        get() = prefs.getLong("streak_start_millis", 0L)
        set(value) = prefs.edit().putLong("streak_start_millis", value).apply()

    var customBlockedDomains: Set<String>
        get() = HashSet(prefs.getStringSet("custom_blocked_domains", emptySet()) ?: emptySet())
        set(value) = prefs.edit().putStringSet("custom_blocked_domains", HashSet(value)).apply()

    var lockedAppPackages: Set<String>
        get() = HashSet(prefs.getStringSet("locked_app_packages", emptySet()) ?: emptySet())
        set(value) = prefs.edit().putStringSet("locked_app_packages", HashSet(value)).apply()

    var pinHash: String?
        get() = prefs.getString("pin_hash", null)
        set(value) = prefs.edit().putString("pin_hash", value).apply()

    var phoneDailyLimitMin: Int
        get() = prefs.getInt("phone_limit_daily_min", 0)
        set(value) = prefs.edit().putInt("phone_limit_daily_min", value.coerceAtLeast(0)).apply()

    var phoneWeeklyLimitMin: Int
        get() = prefs.getInt("phone_limit_weekly_min", 0)
        set(value) = prefs.edit().putInt("phone_limit_weekly_min", value.coerceAtLeast(0)).apply()

    var phoneMonthlyLimitMin: Int
        get() = prefs.getInt("phone_limit_monthly_min", 0)
        set(value) = prefs.edit().putInt("phone_limit_monthly_min", value.coerceAtLeast(0)).apply()

    fun setAppLimits(pkg: String, dailyMin: Int, weeklyMin: Int, monthlyMin: Int) {
        prefs.edit()
            .putInt("limit_d_$pkg", dailyMin.coerceAtLeast(0))
            .putInt("limit_w_$pkg", weeklyMin.coerceAtLeast(0))
            .putInt("limit_m_$pkg", monthlyMin.coerceAtLeast(0))
            .apply()
    }

    fun getAppDailyLimit(pkg: String): Int = prefs.getInt("limit_d_$pkg", 0)
    fun getAppWeeklyLimit(pkg: String): Int = prefs.getInt("limit_w_$pkg", 0)
    fun getAppMonthlyLimit(pkg: String): Int = prefs.getInt("limit_m_$pkg", 0)

    fun hasAnyLimitForApp(pkg: String): Boolean =
        getAppDailyLimit(pkg) > 0 || getAppWeeklyLimit(pkg) > 0 || getAppMonthlyLimit(pkg) > 0 ||
            phoneDailyLimitMin > 0 || phoneWeeklyLimitMin > 0 || phoneMonthlyLimitMin > 0

    fun setAppCustomPin(pkg: String, rawPin: String?) {
        val key = "app_pin_$pkg"
        if (rawPin.isNullOrBlank()) {
            prefs.edit().remove(key).apply()
        } else {
            prefs.edit().putString(key, sha256(rawPin)).apply()
        }
    }

    fun hasAppCustomPin(pkg: String): Boolean = !prefs.getString("app_pin_$pkg", null).isNullOrBlank()

    fun verifyAppUnlockPin(pkg: String, rawPin: String): Boolean {
        val customHash = prefs.getString("app_pin_$pkg", null)
        if (!customHash.isNullOrBlank()) {
            return customHash == sha256(rawPin)
        }
        return verifyPin(rawPin)
    }

    fun canUnlockAppOrPhone(pkg: String): Boolean = hasAppCustomPin(pkg) || hasPin()

    fun ensureStreakInitialized() {
        if (streakStartMillis == 0L) streakStartMillis = System.currentTimeMillis()
    }

    fun getCleanDays(): Long {
        ensureStreakInitialized()
        val diff = System.currentTimeMillis() - streakStartMillis
        return TimeUnit.MILLISECONDS.toDays(diff).coerceAtLeast(0L)
    }

    fun resetStreak() {
        streakStartMillis = System.currentTimeMillis()
    }

    fun hasPin(): Boolean = !pinHash.isNullOrBlank()

    fun setPin(rawPin: String) {
        pinHash = sha256(rawPin)
    }

    fun verifyPin(rawPin: String): Boolean {
        val stored = pinHash ?: return true
        return stored == sha256(rawPin)
    }

    fun grantAdminUnlock(durationMs: Long = 90_000L) {
        prefs.edit().putLong("admin_unlock_until", System.currentTimeMillis() + durationMs).apply()
    }

    fun isAdminUnlocked(): Boolean =
        System.currentTimeMillis() < prefs.getLong("admin_unlock_until", 0L)

    fun grantAppUnlock(pkg: String, durationMs: Long = 600_000L) {
        prefs.edit().putLong("app_unlock_until_$pkg", System.currentTimeMillis() + durationMs).apply()
    }

    fun isAppTemporarilyUnlocked(pkg: String): Boolean =
        System.currentTimeMillis() < prefs.getLong("app_unlock_until_$pkg", 0L)

    fun incrementBlocked() { blockedCount += 1 }
    fun incrementBlurred(delta: Int = 1) { blurredCount += delta }
    fun incrementBlockedSearch() { blockedSearchesCount += 1 }
    fun incrementPornKick() { pornKickCount += 1 }

    private fun sha256(input: String): String {
        val bytes = MessageDigest.getInstance("SHA-256").digest(input.toByteArray())
        return bytes.joinToString("") { "%02x".format(it) }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/UsageLimitManager.kt
package com.blocker.app

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build
import android.os.Process
import java.util.Calendar
import java.util.concurrent.ConcurrentHashMap

class UsageLimitManager(private val context: Context) {

    enum class Period { DAILY, WEEKLY, MONTHLY }

    data class LimitStatus(
        val exceeded: Boolean,
        val period: Period,
        val isPhoneGlobal: Boolean,
        val limitMinutes: Int,
        val usedMinutes: Int,
        val remainingSeconds: Long
    )

    companion object {
        private val IGNORED_SYSTEM_PKGS = setOf(
            "com.android.systemui",
            "com.android.launcher",
            "com.android.launcher3",
            "com.oppo.launcher",
            "com.coloros.launcher",
            "com.google.android.apps.nexuslauncher",
            "com.android.settings"
        )
    }

    private val prefs = PrefsManager(context)
    private val usageStatsManager =
        context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

    private val cachedTotals = ConcurrentHashMap<Period, Pair<Long, Map<String, Long>>>()

    fun hasUsagePermission(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    fun getAppUsageMillis(pkg: String, period: Period): Long {
        val map = getAggregatedUsageMap(period)
        return map[pkg] ?: 0L
    }

    fun getTotalPhoneUsageMillis(period: Period): Long {
        val map = getAggregatedUsageMap(period)
        var sum = 0L
        for ((pkg, ms) in map) {
            if (pkg != context.packageName && !IGNORED_SYSTEM_PKGS.contains(pkg)) {
                sum += ms
            }
        }
        return sum
    }

    fun evaluateAppStatus(pkg: String): LimitStatus? {
        if (!hasUsagePermission()) return null
        if (pkg == context.packageName || IGNORED_SYSTEM_PKGS.contains(pkg)) return null

        val checks = mutableListOf<LimitStatus>()

        val appDaily = prefs.getAppDailyLimit(pkg)
        if (appDaily > 0) checks.add(buildStatus(Period.DAILY, false, appDaily, getAppUsageMillis(pkg, Period.DAILY)))

        val appWeekly = prefs.getAppWeeklyLimit(pkg)
        if (appWeekly > 0) checks.add(buildStatus(Period.WEEKLY, false, appWeekly, getAppUsageMillis(pkg, Period.WEEKLY)))

        val appMonthly = prefs.getAppMonthlyLimit(pkg)
        if (appMonthly > 0) checks.add(buildStatus(Period.MONTHLY, false, appMonthly, getAppUsageMillis(pkg, Period.MONTHLY)))

        val phoneDaily = prefs.phoneDailyLimitMin
        if (phoneDaily > 0) checks.add(buildStatus(Period.DAILY, true, phoneDaily, getTotalPhoneUsageMillis(Period.DAILY)))

        val phoneWeekly = prefs.phoneWeeklyLimitMin
        if (phoneWeekly > 0) checks.add(buildStatus(Period.WEEKLY, true, phoneWeekly, getTotalPhoneUsageMillis(Period.WEEKLY)))

        val phoneMonthly = prefs.phoneMonthlyLimitMin
        if (phoneMonthly > 0) checks.add(buildStatus(Period.MONTHLY, true, phoneMonthly, getTotalPhoneUsageMillis(Period.MONTHLY)))

        if (checks.isEmpty()) return null
        val violated = checks.firstOrNull { it.exceeded }
        if (violated != null) return violated
        return checks.minByOrNull { it.remainingSeconds }
    }

    private fun buildStatus(
        period: Period,
        isPhoneGlobal: Boolean,
        limitMin: Int,
        usedMs: Long
    ): LimitStatus {
        val limitSec = limitMin * 60L
        val usedSec = usedMs / 1000L
        val remainingSec = (limitSec - usedSec).coerceAtLeast(0L)
        return LimitStatus(
            exceeded = usedSec >= limitSec,
            period = period,
            isPhoneGlobal = isPhoneGlobal,
            limitMinutes = limitMin,
            usedMinutes = (usedSec / 60L).toInt(),
            remainingSeconds = remainingSec
        )
    }

    private fun getAggregatedUsageMap(period: Period): Map<String, Long> {
        val now = System.currentTimeMillis()
        val cached = cachedTotals[period]
        if (cached != null && now - cached.first < 4000L) {
            return cached.second
        }

        val startMillis = periodStartMillis(period, now)
        val totals = HashMap<String, Long>()
        val activeStarts = HashMap<String, Long>()

        try {
            val events = usageStatsManager.queryEvents(startMillis, now)
            val event = UsageEvents.Event()
            while (events.hasNextEvent()) {
                events.getNextEvent(event)
                val pkg = event.packageName ?: continue
                when (event.eventType) {
                    UsageEvents.Event.ACTIVITY_RESUMED -> {
                        activeStarts[pkg] = event.timeStamp
                    }
                    UsageEvents.Event.ACTIVITY_PAUSED,
                    UsageEvents.Event.ACTIVITY_STOPPED -> {
                        val started = activeStarts.remove(pkg)
                        if (started != null && event.timeStamp > started) {
                            totals[pkg] = (totals[pkg] ?: 0L) + (event.timeStamp - started)
                        }
                    }
                }
            }
            for ((pkg, started) in activeStarts) {
                if (now > started) {
                    totals[pkg] = (totals[pkg] ?: 0L) + (now - started)
                }
            }
        } catch (_: Exception) {
        }

        cachedTotals[period] = now to totals
        return totals
    }

    private fun periodStartMillis(period: Period, now: Long): Long {
        val cal = Calendar.getInstance().apply { timeInMillis = now }
        cal.set(Calendar.HOUR_OF_DAY, 0)
        cal.set(Calendar.MINUTE, 0)
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        when (period) {
            Period.DAILY -> {}
            Period.WEEKLY -> cal.set(Calendar.DAY_OF_WEEK, cal.firstDayOfWeek)
            Period.MONTHLY -> cal.set(Calendar.DAY_OF_MONTH, 1)
        }
        return cal.timeInMillis
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlocklistManager.kt
package com.blocker.app

import android.content.Context
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.Locale

class BlocklistManager(private val context: Context) {

    private val prefs = PrefsManager(context)

    private val assetBlockedDomains: Set<String> by lazy { loadAssetDomains() }

    private val exactAdultDomains = setOf(
        "pornhub.com", "xvideos.com", "xnxx.com", "xhamster.com", "redtube.com",
        "youporn.com", "tube8.com", "spankbang.com", "eporner.com", "txxx.com",
        "brazzers.com", "bangbros.com", "naughtyamerica.com", "realitykings.com",
        "onlyfans.com", "fansly.com", "chaturbate.com", "stripchat.com", "bongacams.com",
        "cam4.com", "livejasmin.com", "myfreecams.com", "rule34.xxx", "e621.net",
        "nhentai.net", "hanime.tv", "hentaihaven.xxx", "e-hentai.org", "gelbooru.com",
        "beeg.com", "sunporno.com", "tnaflix.com", "hqporner.com", "xnxx2.com",
        "porn.com", "sex.com", "xxx.com", "xnxx.tv", "xhamster.desi", "xhamster19.com",
        "youjizz.com", "drtuber.com", "porntrex.com", "motherless.com", "daftsex.com",
        "efukt.com", "pornhd.com", "xxnx.com", "ixxx.com", "ok.xxx", "fuq.com",
        "thumbzilla.com", "vporn.com", "xtube.com", "keezmovies.com", "empflix.com",
        "alohatube.com", "nuvid.com", "slutload.com", "4tube.com", "pornone.com",
        "fapello.com", "coomer.su", "kemono.su", "simpcity.su", "thothub.to",
        "sxyprn.com", "xhaccess.com", "porntube.com", "anyporn.com", "sexvid.xxx",
        "arabsex.pro", "aflamsex.xxx", "sexlive.com", "camsoda.com", "flirt4free.com"
    )

    private val adultDomainKeywords = listOf(
        "porn", "xvideos", "xnxx", "xhamster", "redtube", "youporn", "spankbang",
        "hentai", "rule34", "chaturbate", "stripchat", "camgirl", "bongacams",
        "erotic", "nsfw", "xxx", "sexvideo", "adultvideo", "brazzers", "bangbros",
        "onlyfans", "fapello", "nude", "milf", "shemale", "javhd", "livejasmin",
        "pornhub", "eporner", "youjizz", "motherless", "beeg"
    )

    private val dohBypassDomains = setOf(
        "dns.google", "dns.google.com", "8888.google",
        "cloudflare-dns.com", "mozilla.cloudflare-dns.com", "1dot1dot1dot1.cloudflare-dns.com",
        "dns.quad9.net", "dns9.quad9.net",
        "dns.adguard.com", "dns.adguard-dns.com",
        "doh.opendns.com", "doh.cleanbrowsing.org",
        "dns.nextdns.io", "doh.dns.apple.com"
    )

    val explicitSearchKeywords = listOf(
        "porn", "pornhub", "xvideos", "xnxx", "xhamster", "hentai", "nsfw",
        "onlyfans", "fansly", "nude", "nudes", "naked", "xxx", "boobs", "pussy", "dick",
        "blowjob", "anal", "milf", "threesome", "sex video", "hot girls", "brazzers",
        "stripchat", "chaturbate", "rule34", "erotic", "18+", "+18", "camgirl",
        "potentially sensitive", "sensitive content", "content warning",
        "سكس", "افلام سكس", "سكس عربي", "بورن", "بورنو", "إباحي", "اباحية",
        "افلام اباحية", "مقاطع سكس", "نيك", "طيز", "كس", "بزاز", "شرموطة",
        "قحبة", "عاري", "عارية", "ملط", "للكبار فقط", "محتوى حساس", "دياثة", "محارم",
        "افلام للكبار", "صور عارية", "مواقع اباحية", "فيديو سكس"
    )

    fun isDomainBlocked(rawDomain: String): Boolean {
        val domain = rawDomain.trim().lowercase(Locale.US).trimEnd('.')
        if (domain.isEmpty()) return false

        if (prefs.isAntiBypassDnsEnabled && matchesDomainSet(domain, dohBypassDomains)) {
            return true
        }

        val custom = prefs.customBlockedDomains
        if (custom.isNotEmpty() && matchesDomainSet(domain, custom)) return true
        if (matchesDomainSet(domain, exactAdultDomains)) return true
        if (assetBlockedDomains.isNotEmpty() && matchesDomainSet(domain, assetBlockedDomains)) return true

        for (keyword in adultDomainKeywords) {
            if (domain.contains(keyword)) return true
        }
        return false
    }

    fun containsExplicitKeyword(text: String): Boolean {
        val clean = text.trim().lowercase(Locale.getDefault())
        if (clean.length < 2) return false
        return explicitSearchKeywords.any { clean.contains(it) }
    }

    private fun matchesDomainSet(domain: String, set: Set<String>): Boolean {
        if (set.contains(domain)) return true
        var idx = domain.indexOf('.')
        while (idx != -1) {
            val parent = domain.substring(idx + 1)
            if (set.contains(parent)) return true
            idx = domain.indexOf('.', idx + 1)
        }
        return false
    }

    private fun loadAssetDomains(): Set<String> {
        val set = HashSet<String>(4096)
        try {
            context.assets.open("adult_domains.txt").use { input ->
                BufferedReader(InputStreamReader(input)).use { reader ->
                    var line: String? = reader.readLine()
                    while (line != null) {
                        val trimmed = line.trim().lowercase(Locale.US)
                        if (trimmed.isNotEmpty() && !trimmed.startsWith("#")) {
                            val parts = trimmed.split(Regex("\\s+"))
                            val domain = if (parts.size >= 2) parts[1] else parts[0]
                            if (domain.contains(".") && domain != "0.0.0.0" && domain != "127.0.0.1") {
                                set.add(domain)
                            }
                        }
                        line = reader.readLine()
                    }
                }
            }
        } catch (_: Exception) {
        }
        return set
    }
}
EOF
