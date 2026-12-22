#!/usr/bin/env bash
# PROTECCION_V2
set -e

rm -rf app/src/main/java/com/proteccion
mkdir -p app/src/main/java/com/blocker/app
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/mipmap-anydpi-v26
mkdir -p app/src/main/res/mipmap-anydpi-v33
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/values-en
mkdir -p app/src/main/res/xml
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/assets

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
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

cat << 'EOF' > app/proguard-rules.pro
-keep class org.tensorflow.lite.** { *; }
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
        versionCode = 2
        versionName = "2.0.0"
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
            android:name=".SettingsActivity"
            android:exported="false"
            android:parentActivityName=".MainActivity" />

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
                android:value="Local DNS filtering VPN for adult content blocking" />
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
            </intent-filter>
        </receiver>

    </application>
</manifest>
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlockerApp.kt
package com.blocker.app

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat

class BlockerApp : Application() {

    companion object {
        const val CHANNEL_VPN_ID = "blocker_vpn_channel"
        const val CHANNEL_GUARD_ID = "blocker_screen_guard_channel"
    }

    override fun onCreate() {
        super.onCreate()
        val prefs = PrefsManager(this)
        prefs.ensureStreakInitialized()
        AppCompatDelegate.setApplicationLocales(
            LocaleListCompat.forLanguageTags(prefs.languageCode)
        )
        createNotificationChannels()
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
        context.getSharedPreferences("blocker_v2_prefs", Context.MODE_PRIVATE)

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
        get() = prefs.getBoolean("solid_black_cover", true)
        set(value) = prefs.edit().putBoolean("solid_black_cover", value).apply()

    var isSearchGuardEnabled: Boolean
        get() = prefs.getBoolean("search_guard_enabled", true)
        set(value) = prefs.edit().putBoolean("search_guard_enabled", value).apply()

    var isAntiBypassDnsEnabled: Boolean
        get() = prefs.getBoolean("anti_bypass_dns", true)
        set(value) = prefs.edit().putBoolean("anti_bypass_dns", value).apply()

    var isAntiTamperEnabled: Boolean
        get() = prefs.getBoolean("anti_tamper_enabled", true)
        set(value) = prefs.edit().putBoolean("anti_tamper_enabled", value).apply()

    var isStrictLockMode: Boolean
        get() = prefs.getBoolean("strict_lock_mode", false)
        set(value) = prefs.edit().putBoolean("strict_lock_mode", value).apply()

    // 0 = Normal, 1 = High (Default), 2 = Maximum
    var blurSensitivity: Int
        get() = prefs.getInt("blur_sensitivity", 1)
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

    var streakStartMillis: Long
        get() = prefs.getLong("streak_start_millis", 0L)
        set(value) = prefs.edit().putLong("streak_start_millis", value).apply()

    var customBlockedDomains: Set<String>
        get() = prefs.getStringSet("custom_blocked_domains", emptySet()) ?: emptySet()
        set(value) = prefs.edit().putStringSet("custom_blocked_domains", value).apply()

    var lockedAppPackages: Set<String>
        get() = prefs.getStringSet("locked_app_packages", emptySet()) ?: emptySet()
        set(value) = prefs.edit().putStringSet("locked_app_packages", value).apply()

    var pinHash: String?
        get() = prefs.getString("pin_hash", null)
        set(value) = prefs.edit().putString("pin_hash", value).apply()

    var tempUnlockUntilMillis: Long
        get() = prefs.getLong("temp_unlock_until", 0L)
        set(value) = prefs.edit().putLong("temp_unlock_until", value).apply()

    fun ensureStreakInitialized() {
        if (streakStartMillis == 0L) {
            streakStartMillis = System.currentTimeMillis()
        }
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

    fun grantTemporaryUnlock(durationMs: Long = 90_000L) {
        tempUnlockUntilMillis = System.currentTimeMillis() + durationMs
    }

    fun isTemporarilyUnlocked(): Boolean = System.currentTimeMillis() < tempUnlockUntilMillis

    fun incrementBlocked() { blockedCount += 1 }
    fun incrementBlurred(delta: Int = 1) { blurredCount += delta }
    fun incrementBlockedSearch() { blockedSearchesCount += 1 }

    private fun sha256(input: String): String {
        val bytes = MessageDigest.getInstance("SHA-256").digest(input.toByteArray())
        return bytes.joinToString("") { "%02x".format(it) }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlocklistManager.kt
package com.blocker.app

import android.content.Context
import java.util.Locale

class BlocklistManager(context: Context) {

    private val prefs = PrefsManager(context)

    private val exactAdultDomains = setOf(
        "pornhub.com", "xvideos.com", "xnxx.com", "xhamster.com", "redtube.com",
        "youporn.com", "tube8.com", "spankbang.com", "eporner.com", "txxx.com",
        "brazzers.com", "bangbros.com", "naughtyamerica.com", "realitykings.com",
        "onlyfans.com", "chaturbate.com", "stripchat.com", "bongacams.com",
        "cam4.com", "livejasmin.com", "myfreecams.com", "rule34.xxx",
        "nhentai.net", "hanime.tv", "hentaihaven.xxx", "e-hentai.org",
        "beeg.com", "sunporno.com", "tnaflix.com", "hqporner.com",
        "porn.com", "sex.com", "xxx.com", "xnxx.tv", "xhamster.desi",
        "youjizz.com", "drtuber.com", "porntrex.com", "motherless.com",
        "efukt.com", "pornhd.com", "xxnx.com", "ixxx.com", "ok.xxx"
    )

    private val adultDomainKeywords = listOf(
        "porn", "xvideos", "xnxx", "xhamster", "redtube", "youporn",
        "hentai", "rule34", "chaturbate", "stripchat", "camgirl",
        "erotic", "nsfw", "xxx", "sexvideo", "adultvideo", "brazzers",
        "onlyfans", "fap", "nude", "milf", "shemale", "jav"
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
        "onlyfans", "nude", "nudes", "naked", "xxx", "boobs", "pussy", "dick",
        "blowjob", "anal", "milf", "threesome", "sex video", "hot girls",
        "stripchat", "chaturbate", "rule34", "erotic", "18+", "+18",
        "potentially sensitive", "sensitive content",
        "سكس", "افلام سكس", "سكس عربي", "بورن", "بورنو", "إباحي", "اباحية",
        "افلام اباحية", "مقاطع سكس", "نيك", "طيز", "كس", "بزاز", "شرموطة",
        "قحبة", "عاري", "عارية", "ملط", "للكبار فقط", "محتوى حساس", "دياثة", "محارم"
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
        for (entry in set) {
            if (domain.endsWith(".$entry")) return true
        }
        return false
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlockerVpnService.kt
package com.blocker.app

import android.app.Notification
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import androidx.core.app.NotificationCompat
import java.io.FileInputStream
import java.io.FileOutputStream
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.nio.ByteBuffer
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class BlockerVpnService : VpnService() {

    companion object {
        const val ACTION_START = "com.blocker.app.VPN_START"
        const val ACTION_STOP = "com.blocker.app.VPN_STOP"
        private const val NOTIFICATION_ID = 1001
        private const val VPN_ADDRESS = "10.10.10.2"
        private const val VPN_DNS = "10.10.10.1"

        @Volatile
        var isRunning: Boolean = false
            private set
    }

    private var vpnInterface: ParcelFileDescriptor? = null
    private val runningFlag = AtomicBoolean(false)
    private val executor = Executors.newCachedThreadPool()
    private lateinit var prefs: PrefsManager
    private lateinit var blocklist: BlocklistManager

    override fun onCreate() {
        super.onCreate()
        prefs = PrefsManager(this)
        blocklist = BlocklistManager(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopVpn()
            return START_NOT_STICKY
        }
        startVpn()
        return START_STICKY
    }

    override fun onRevoke() {
        stopVpn()
        super.onRevoke()
    }

    private fun startVpn() {
        if (runningFlag.getAndSet(true)) return

        val notification = buildNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }

        val builder = Builder()
            .setSession("Blocker Local DNS Shield")
            .addAddress(VPN_ADDRESS, 32)
            .addDnsServer(VPN_DNS)
            .addRoute(VPN_DNS, 32)
            .setMtu(1500)

        try {
            builder.addDisallowedApplication(packageName)
        } catch (_: Exception) {
        }

        vpnInterface = builder.establish()
        if (vpnInterface == null) {
            runningFlag.set(false)
            isRunning = false
            stopSelf()
            return
        }

        isRunning = true
        prefs.isVpnProtectionEnabled = true
        executor.execute { runPacketLoop() }
    }

    private fun runPacketLoop() {
        val fd = vpnInterface ?: return
        val input = FileInputStream(fd.fileDescriptor)
        val output = FileOutputStream(fd.fileDescriptor)
        val buffer = ByteArray(32767)

        try {
            while (runningFlag.get()) {
                val length = input.read(buffer)
                if (length <= 0) {
                    Thread.sleep(10)
                    continue
                }
                val packetCopy = buffer.copyOf(length)
                executor.execute {
                    handleIpPacket(packetCopy, output)
                }
            }
        } catch (_: Exception) {
        } finally {
            try {
                input.close()
                output.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun handleIpPacket(packet: ByteArray, output: FileOutputStream) {
        if (packet.size < 28) return
        val version = (packet[0].toInt() ushr 4) and 0x0F
        if (version != 4) return

        val ihl = (packet[0].toInt() and 0x0F) * 4
        if (ihl < 20 || packet.size < ihl + 8) return

        val protocol = packet[9].toInt() and 0xFF
        if (protocol != 17) return

        val srcIp = packet.copyOfRange(12, 16)
        val dstIp = packet.copyOfRange(16, 20)

        val srcPort = ((packet[ihl].toInt() and 0xFF) shl 8) or (packet[ihl + 1].toInt() and 0xFF)
        val dstPort = ((packet[ihl + 2].toInt() and 0xFF) shl 8) or (packet[ihl + 3].toInt() and 0xFF)
        if (dstPort != 53) return

        val dnsOffset = ihl + 8
        if (packet.size <= dnsOffset + 12) return
        val dnsPayload = packet.copyOfRange(dnsOffset, packet.size)

        val domain = extractDnsQueryDomain(dnsPayload)
        val responseDns: ByteArray? = if (domain != null && blocklist.isDomainBlocked(domain)) {
            prefs.incrementBlocked()
            buildNxDomainResponse(dnsPayload)
        } else {
            forwardDnsQuery(dnsPayload)
        }

        if (responseDns != null) {
            val responsePacket = buildIpv4UdpPacket(
                srcIp = dstIp,
                dstIp = srcIp,
                srcPort = dstPort,
                dstPort = srcPort,
                payload = responseDns
            )
            synchronized(output) {
                try {
                    output.write(responsePacket)
                } catch (_: Exception) {
                }
            }
        }
    }

    private fun extractDnsQueryDomain(dns: ByteArray): String? {
        if (dns.size < 13) return null
        var idx = 12
        val sb = StringBuilder()
        while (idx < dns.size) {
            val len = dns[idx].toInt() and 0xFF
            if (len == 0) break
            if ((len and 0xC0) == 0xC0) break
            idx++
            if (idx + len > dns.size) return null
            if (sb.isNotEmpty()) sb.append('.')
            sb.append(String(dns, idx, len, Charsets.US_ASCII))
            idx += len
        }
        return sb.toString().ifEmpty { null }
    }

    private fun buildNxDomainResponse(query: ByteArray): ByteArray {
        val resp = query.copyOf()
        if (resp.size >= 4) {
            resp[2] = ((resp[2].toInt() and 0x01) or 0x81).toByte()
            resp[3] = 0x83.toByte()
        }
        return resp
    }

    private fun forwardDnsQuery(query: ByteArray): ByteArray? {
        var socket: DatagramSocket? = null
        return try {
            socket = DatagramSocket()
            protect(socket)
            socket.soTimeout = 3500
            val upstream = InetAddress.getByName(prefs.upstreamDns)
            val reqPacket = DatagramPacket(query, query.size, upstream, 53)
            socket.send(reqPacket)

            val respBuf = ByteArray(4096)
            val respPacket = DatagramPacket(respBuf, respBuf.size)
            socket.receive(respPacket)
            respBuf.copyOf(respPacket.length)
        } catch (_: Exception) {
            null
        } finally {
            try {
                socket?.close()
            } catch (_: Exception) {
            }
        }
    }

    private fun buildIpv4UdpPacket(
        srcIp: ByteArray,
        dstIp: ByteArray,
        srcPort: Int,
        dstPort: Int,
        payload: ByteArray
    ): ByteArray {
        val totalLen = 20 + 8 + payload.size
        val out = ByteBuffer.allocate(totalLen)

        out.put(0x45.toByte())
        out.put(0x00.toByte())
        out.putShort(totalLen.toShort())
        out.putShort(0)
        out.putShort(0x4000.toShort())
        out.put(64.toByte())
        out.put(17.toByte())
        out.putShort(0)
        out.put(srcIp)
        out.put(dstIp)

        out.putShort(srcPort.toShort())
        out.putShort(dstPort.toShort())
        out.putShort((8 + payload.size).toShort())
        out.putShort(0)
        out.put(payload)

        val arr = out.array()
        val ipChecksum = computeIpChecksum(arr, 20)
        arr[10] = ((ipChecksum ushr 8) and 0xFF).toByte()
        arr[11] = (ipChecksum and 0xFF).toByte()
        return arr
    }

    private fun computeIpChecksum(buf: ByteArray, len: Int): Int {
        var sum = 0
        var i = 0
        while (i < len) {
            val high = buf[i].toInt() and 0xFF
            val low = if (i + 1 < len) buf[i + 1].toInt() and 0xFF else 0
            sum += (high shl 8) or low
            i += 2
        }
        while ((sum ushr 16) != 0) {
            sum = (sum and 0xFFFF) + (sum ushr 16)
        }
        return sum.inv() and 0xFFFF
    }

    private fun buildNotification(): Notification {
        val openIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(this, BlockerApp.CHANNEL_VPN_ID)
            .setContentTitle(getString(R.string.vpn_notif_title))
            .setContentText(getString(R.string.vpn_notif_desc))
            .setSmallIcon(R.drawable.ic_shield_mono)
            .setContentIntent(openIntent)
            .setOngoing(true)
            .build()
    }

    private fun stopVpn() {
        runningFlag.set(false)
        isRunning = false
        prefs.isVpnProtectionEnabled = false
        try {
            vpnInterface?.close()
        } catch (_: Exception) {
        }
        vpnInterface = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        runningFlag.set(false)
        isRunning = false
        try {
            vpnInterface?.close()
        } catch (_: Exception) {
        }
        executor.shutdownNow()
        super.onDestroy()
    }
}
EOF
