#!/usr/bin/env bash
set -e

cat << 'EOF' > app/src/main/java/com/proteccion/app/NsfwClassifier.kt
package com.proteccion.app

import android.content.Context
import android.graphics.Bitmap
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel

class NsfwClassifier(context: Context) {

    data class Result(
        val drawings: Float,
        val hentai: Float,
        val neutral: Float,
        val porn: Float,
        val sexy: Float,
        val shouldBlur: Boolean
    )

    private var interpreter: Interpreter? = null
    private var inputSize = 224
    val isModelLoaded: Boolean
        get() = interpreter != null

    init {
        try {
            val afd = context.assets.openFd("nsfw_model.tflite")
            FileInputStream(afd.fileDescriptor).use { fis ->
                val channel = fis.channel
                val mapped = channel.map(
                    FileChannel.MapMode.READ_ONLY,
                    afd.startOffset,
                    afd.declaredLength
                )
                val options = Interpreter.Options().apply { setNumThreads(4) }
                val interp = Interpreter(mapped, options)
                val shape = interp.getInputTensor(0).shape()
                if (shape.size >= 3) inputSize = shape[1]
                interpreter = interp
            }
            afd.close()
        } catch (_: Exception) {
            interpreter = null
        }
    }

    @Synchronized
    fun classify(bitmap: Bitmap, sensitivity: Int): Result? {
        val interp = interpreter ?: return null
        val scaled = Bitmap.createScaledBitmap(bitmap, inputSize, inputSize, true)
        val buffer = ByteBuffer.allocateDirect(4 * inputSize * inputSize * 3).apply {
            order(ByteOrder.nativeOrder())
        }

        val pixels = IntArray(inputSize * inputSize)
        scaled.getPixels(pixels, 0, inputSize, 0, 0, inputSize, inputSize)
        for (pixel in pixels) {
            buffer.putFloat(((pixel shr 16) and 0xFF) / 255.0f)
            buffer.putFloat(((pixel shr 8) and 0xFF) / 255.0f)
            buffer.putFloat((pixel and 0xFF) / 255.0f)
        }
        if (scaled != bitmap) scaled.recycle()

        val output = Array(1) { FloatArray(5) }
        interp.run(buffer, output)
        val scores = output[0]

        val drawings = scores[0]
        val hentai = scores[1]
        val neutral = scores[2]
        val porn = scores[3]
        val sexy = scores[4]

        val (pornThresh, hentaiThresh, sexyThresh) = when (sensitivity) {
            0 -> Triple(0.65f, 0.65f, 0.80f)
            2 -> Triple(0.35f, 0.35f, 0.45f)
            else -> Triple(0.50f, 0.50f, 0.65f)
        }

        val safeDominant = (neutral + drawings) > 0.65f && porn < 0.30f && hentai < 0.30f
        val unsafe = !safeDominant && (
            porn >= pornThresh ||
            hentai >= hentaiThresh ||
            sexy >= sexyThresh
        )

        return Result(drawings, hentai, neutral, porn, sexy, unsafe)
    }

    fun close() {
        try {
            interpreter?.close()
        } catch (_: Exception) {
        }
        interpreter = null
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/proteccion/app/OverlayBlurManager.kt
package com.proteccion.app

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Rect
import android.graphics.RenderEffect
import android.graphics.Shader
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.TextView

class OverlayBlurManager(private val context: Context) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val activeOverlays = mutableListOf<View>()

    fun showBlurOverlays(rects: List<Rect>) {
        clearOverlays()
        if (rects.isEmpty()) return

        for (rect in rects) {
            if (rect.width() < 80 || rect.height() < 80) continue
            val view = createBlurCardView()
            val params = WindowManager.LayoutParams(
                rect.width(),
                rect.height(),
                WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.TRANSLUCENT
            ).apply {
                gravity = Gravity.TOP or Gravity.START
                x = rect.left
                y = rect.top
            }

            try {
                windowManager.addView(view, params)
                activeOverlays.add(view)
            } catch (_: Exception) {
            }
        }
    }

    fun clearOverlays() {
        if (activeOverlays.isEmpty()) return
        for (view in activeOverlays) {
            try {
                windowManager.removeViewImmediate(view)
            } catch (_: Exception) {
            }
        }
        activeOverlays.clear()
    }

    private fun createBlurCardView(): View {
        val container = FrameLayout(context)
        val bg = GradientDrawable().apply {
            setColor(Color.argb(242, 11, 18, 34))
            cornerRadius = 32f
            setStroke(2, Color.argb(140, 56, 189, 248))
        }
        container.background = bg

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                container.setRenderEffect(
                    RenderEffect.createBlurEffect(22f, 22f, Shader.TileMode.CLAMP)
                )
            } catch (_: Exception) {
            }
        }

        val pillBg = GradientDrawable().apply {
            setColor(Color.argb(220, 15, 23, 42))
            cornerRadius = 40f
            setStroke(2, Color.argb(180, 16, 185, 129))
        }

        val label = TextView(context).apply {
            text = context.getString(R.string.blur_overlay_badge)
            setTextColor(Color.parseColor("#F8FAFC"))
            textSize = 12f
            background = pillBg
            gravity = Gravity.CENTER
            setPadding(28, 12, 28, 12)
        }
        val lp = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.WRAP_CONTENT,
            FrameLayout.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER
        )
        container.addView(label, lp)
        return container
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/proteccion/app/ProteccionAccessibilityService.kt
package com.proteccion.app

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Rect
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Display
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class ProteccionAccessibilityService : AccessibilityService() {

    companion object {
        @Volatile
        var isServiceRunning: Boolean = false
            private set

        private val IGNORED_PACKAGES = setOf(
            "com.proteccion.app",
            "com.android.systemui"
        )

        private val X_PACKAGES = setOf(
            "com.twitter.android",
            "com.twitter.android.lite"
        )
    }

    private lateinit var prefs: PrefsManager
    private lateinit var blocklist: BlocklistManager
    private lateinit var classifier: NsfwClassifier
    private lateinit var overlayManager: OverlayBlurManager

    private val mainHandler = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val isProcessing = AtomicBoolean(false)
    private var lastScanTime = 0L
    private val settleRunnable = Runnable { scanActiveWindow() }

    override fun onServiceConnected() {
        super.onServiceConnected()
        isServiceRunning = true
        prefs = PrefsManager(this)
        blocklist = BlocklistManager(this)
        classifier = NsfwClassifier(this)
        overlayManager = OverlayBlurManager(this)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val pkg = event.packageName?.toString() ?: return

        if (prefs.isAntiTamperEnabled && prefs.hasPin() && !prefs.isTemporarilyUnlocked()) {
            if (pkg == "com.android.settings" ||
                pkg == "com.google.android.packageinstaller" ||
                pkg == "com.android.packageinstaller"
            ) {
                if (isSensitiveProteccionSettingsScreen(rootInActiveWindow)) {
                    mainHandler.post { overlayManager.clearOverlays() }
                    launchPinChallenge()
                    return
                }
            }
        }

        if (event.eventType == AccessibilityEvent.TYPE_VIEW_SCROLLED) {
            mainHandler.post { overlayManager.clearOverlays() }
            mainHandler.removeCallbacks(settleRunnable)
            mainHandler.postDelayed(settleRunnable, 380L)
            return
        }

        scanActiveWindow()
    }

    private fun scanActiveWindow() {
        val root = rootInActiveWindow ?: return
        val pkg = root.packageName?.toString() ?: return

        if (!prefs.isAutoBlurEnabled || IGNORED_PACKAGES.contains(pkg) || pkg == "com.android.settings") {
            mainHandler.post { overlayManager.clearOverlays() }
            return
        }

        val now = System.currentTimeMillis()
        if (now - lastScanTime < 550L || isProcessing.get()) return
        lastScanTime = now

        val mediaRects = mutableListOf<Rect>()
        val textBlockedRects = mutableListOf<Rect>()
        val isXApp = X_PACKAGES.contains(pkg)

        collectTargetRects(root, mediaRects, textBlockedRects, isXApp)

        if (mediaRects.isEmpty() && textBlockedRects.isEmpty()) {
            mainHandler.post { overlayManager.clearOverlays() }
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && classifier.isModelLoaded && mediaRects.isNotEmpty()) {
            isProcessing.set(true)
            takeScreenshot(
                Display.DEFAULT_DISPLAY,
                worker,
                object : TakeScreenshotCallback {
                    override fun onSuccess(screenshot: ScreenshotResult) {
                        try {
                            val hb = screenshot.hardwareBuffer
                            val wrapped = Bitmap.wrapHardwareBuffer(hb, screenshot.colorSpace)
                            val screenBmp = wrapped?.copy(Bitmap.Config.ARGB_8888, false)
                            wrapped?.recycle()
                            hb.close()

                            val flaggedRects = mutableListOf<Rect>()
                            flaggedRects.addAll(textBlockedRects)

                            if (screenBmp != null) {
                                val sensitivity = prefs.blurSensitivity
                                for (r in mediaRects.take(6)) {
                                    val safeRect = Rect(
                                        r.left.coerceIn(0, screenBmp.width - 1),
                                        r.top.coerceIn(0, screenBmp.height - 1),
                                        r.right.coerceIn(1, screenBmp.width),
                                        r.bottom.coerceIn(1, screenBmp.height)
                                    )
                                    if (safeRect.width() < 80 || safeRect.height() < 80) continue
                                    val crop = Bitmap.createBitmap(
                                        screenBmp,
                                        safeRect.left,
                                        safeRect.top,
                                        safeRect.width(),
                                        safeRect.height()
                                    )
                                    val res = classifier.classify(crop, sensitivity)
                                    crop.recycle()
                                    if (res?.shouldBlur == true) {
                                        flaggedRects.add(safeRect)
                                    }
                                }
                                screenBmp.recycle()
                            }

                            if (flaggedRects.isNotEmpty()) {
                                prefs.incrementBlurred(flaggedRects.size)
                            }
                            mainHandler.post { overlayManager.showBlurOverlays(flaggedRects) }
                        } catch (_: Exception) {
                        } finally {
                            isProcessing.set(false)
                        }
                    }

                    override fun onFailure(errorCode: Int) {
                        isProcessing.set(false)
                        if (textBlockedRects.isNotEmpty()) {
                            mainHandler.post { overlayManager.showBlurOverlays(textBlockedRects) }
                        }
                    }
                }
            )
        } else if (textBlockedRects.isNotEmpty()) {
            mainHandler.post { overlayManager.showBlurOverlays(textBlockedRects) }
        }
    }

    private fun collectTargetRects(
        node: AccessibilityNodeInfo?,
        mediaOut: MutableList<Rect>,
        textOut: MutableList<Rect>,
        isXApp: Boolean
    ) {
        if (node == null) return
        val className = node.className?.toString() ?: ""
        val viewId = node.viewIdResourceName ?: ""
        val desc = node.contentDescription?.toString()?.lowercase() ?: ""
        val text = node.text?.toString()?.lowercase() ?: ""

        val bounds = Rect()
        node.getBoundsInScreen(bounds)

        val screenWidth = resources.displayMetrics.widthPixels
        val screenHeight = resources.displayMetrics.heightPixels

        val isReasonableMediaSize =
            bounds.width() >= 180 &&
            bounds.height() >= 150 &&
            !(bounds.width() > screenWidth * 0.96 && bounds.height() > screenHeight * 0.92)

        if (isReasonableMediaSize) {
            val isMediaClass =
                className.contains("Image", ignoreCase = true) ||
                className.contains("Video", ignoreCase = true) ||
                className.contains("SurfaceView", ignoreCase = true) ||
                className.contains("TextureView", ignoreCase = true) ||
                className.contains("PlayerView", ignoreCase = true) ||
                className.contains("Drawee", ignoreCase = true)

            val isXMediaNode = isXApp && (
                viewId.contains("media", ignoreCase = true) ||
                viewId.contains("video", ignoreCase = true) ||
                viewId.contains("image", ignoreCase = true) ||
                viewId.contains("tweet_media", ignoreCase = true) ||
                desc.contains("image") ||
                desc.contains("video") ||
                desc.contains("gif") ||
                desc.contains("صورة") ||
                desc.contains("فيديو")
            )

            if (isMediaClass || isXMediaNode) mediaOut.add(bounds)
        }

        if (isXApp && prefs.isXStrictEnabled && bounds.width() >= 200 && bounds.height() >= 120) {
            val combined = "$text $desc"
            if (blocklist.sensitiveTextKeywords.any { combined.contains(it) }) {
                textOut.add(bounds)
            }
        }

        for (i in 0 until node.childCount) {
            collectTargetRects(node.getChild(i), mediaOut, textOut, isXApp)
        }
    }

    private fun isSensitiveProteccionSettingsScreen(root: AccessibilityNodeInfo?): Boolean {
        if (root == null) return false
        val texts = mutableListOf<String>()
        gatherTexts(root, texts, 0)
        val joined = texts.joinToString(" ").lowercase()

        val mentionsApp = joined.contains("proteccion")
        val mentionsDangerAction =
            joined.contains("uninstall") || joined.contains("إلغاء التثبيت") ||
            joined.contains("deactivate") || joined.contains("إلغاء التنشيط") ||
            joined.contains("force stop") || joined.contains("إيقاف إجباري") ||
            joined.contains("device admin") || joined.contains("مسؤول الجهاز") ||
            joined.contains("accessibility") || joined.contains("إمكانية الوصول")

        return mentionsApp && mentionsDangerAction
    }

    private fun gatherTexts(node: AccessibilityNodeInfo?, out: MutableList<String>, depth: Int) {
        if (node == null || depth > 12) return
        node.text?.toString()?.let { out.add(it) }
        node.contentDescription?.toString()?.let { out.add(it) }
        for (i in 0 until node.childCount) {
            gatherTexts(node.getChild(i), out, depth + 1)
        }
    }

    private fun launchPinChallenge() {
        val intent = Intent(this, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            putExtra("require_pin_unlock", true)
        }
        startActivity(intent)
    }

    override fun onInterrupt() {
        mainHandler.post { overlayManager.clearOverlays() }
    }

    override fun onDestroy() {
        isServiceRunning = false
        mainHandler.removeCallbacksAndMessages(null)
        mainHandler.post { overlayManager.clearOverlays() }
        classifier.close()
        worker.shutdownNow()
        super.onDestroy()
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/proteccion/app/ProteccionAdminReceiver.kt
package com.proteccion.app

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent

class ProteccionAdminReceiver : DeviceAdminReceiver() {
    override fun onDisableRequested(context: Context, intent: Intent): CharSequence {
        return context.getString(R.string.admin_disable_warning)
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/proteccion/app/BootReceiver.kt
package com.proteccion.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.Build

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != Intent.ACTION_BOOT_COMPLETED) return
        val prefs = PrefsManager(context)
        if (prefs.isVpnProtectionEnabled && VpnService.prepare(context) == null) {
            val vpnIntent = Intent(context, ProteccionVpnService::class.java).apply {
                action = ProteccionVpnService.ACTION_START
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(vpnIntent)
            } else {
                context.startService(vpnIntent)
            }
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/proteccion/app/MainActivity.kt
package com.proteccion.app

import android.Manifest
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.VpnService
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.EditText
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.content.ContextCompat
import androidx.core.os.LocaleListCompat
import com.proteccion.app.databinding.ActivityMainBinding

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private lateinit var prefs: PrefsManager
    private lateinit var dpm: DevicePolicyManager
    private lateinit var adminComponent: ComponentName

    private val vpnPermissionLauncher =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { result ->
            if (result.resultCode == RESULT_OK) {
                startVpnService()
            } else {
                Toast.makeText(this, R.string.vpn_permission_denied, Toast.LENGTH_SHORT).show()
                refreshStatus()
            }
        }

    private val notifPermissionLauncher =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) { }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = PrefsManager(this)
        dpm = getSystemService(DevicePolicyManager::class.java)
        adminComponent = ComponentName(this, ProteccionAdminReceiver::class.java)

        requestNotificationPermissionIfNeeded()
        setupListeners()

        if (intent?.getBooleanExtra("require_pin_unlock", false) == true && prefs.hasPin()) {
            showPinVerifyDialog {
                prefs.grantTemporarySettingsUnlock()
                Toast.makeText(this, R.string.temp_unlock_granted, Toast.LENGTH_LONG).show()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        refreshStatus()
    }

    private fun setupListeners() {
        binding.btnQuickLang.setOnClickListener {
            val next = if (prefs.languageCode == "en") "ar-EG" else "en"
            prefs.languageCode = next
            AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags(next))
        }

        binding.btnToggleVpn.setOnClickListener {
            if (ProteccionVpnService.isRunning) {
                if (prefs.hasPin()) {
                    showPinVerifyDialog { stopVpnService() }
                } else {
                    stopVpnService()
                }
            } else {
                val prepare = VpnService.prepare(this)
                if (prepare != null) {
                    vpnPermissionLauncher.launch(prepare)
                } else {
                    startVpnService()
                }
            }
        }

        binding.btnEnableAccessibility.setOnClickListener {
            Toast.makeText(this, R.string.oppo_restricted_hint, Toast.LENGTH_LONG).show()
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        }

        binding.btnEnableAdmin.setOnClickListener {
            if (isDeviceAdminActive()) {
                if (prefs.hasPin()) {
                    showPinVerifyDialog {
                        prefs.grantTemporarySettingsUnlock()
                        dpm.removeActiveAdmin(adminComponent)
                        refreshStatus()
                    }
                } else {
                    dpm.removeActiveAdmin(adminComponent)
                    refreshStatus()
                }
            } else {
                val intent = Intent(DevicePolicyManager.ACTION_ADD_DEVICE_ADMIN).apply {
                    putExtra(DevicePolicyManager.EXTRA_DEVICE_ADMIN, adminComponent)
                    putExtra(
                        DevicePolicyManager.EXTRA_ADD_EXPLANATION,
                        getString(R.string.admin_explanation)
                    )
                }
                startActivity(intent)
            }
        }

        binding.btnOpenSettings.setOnClickListener {
            if (prefs.hasPin() && !prefs.isTemporarilyUnlocked()) {
                showPinVerifyDialog {
                    prefs.grantTemporarySettingsUnlock()
                    startActivity(Intent(this, SettingsActivity::class.java))
                }
            } else {
                startActivity(Intent(this, SettingsActivity::class.java))
            }
        }
    }

    private fun startVpnService() {
        val intent = Intent(this, ProteccionVpnService::class.java).apply {
            action = ProteccionVpnService.ACTION_START
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
        binding.root.postDelayed({ refreshStatus() }, 400)
    }

    private fun stopVpnService() {
        val intent = Intent(this, ProteccionVpnService::class.java).apply {
            action = ProteccionVpnService.ACTION_STOP
        }
        startService(intent)
        binding.root.postDelayed({ refreshStatus() }, 400)
    }

    private fun refreshStatus() {
        val vpnOn = ProteccionVpnService.isRunning
        val accOn = ProteccionAccessibilityService.isServiceRunning
        val adminOn = isDeviceAdminActive()

        updateBadge(binding.tvVpnStatus, vpnOn)
        binding.btnToggleVpn.text = if (vpnOn) getString(R.string.btn_stop) else getString(R.string.btn_activate)

        updateBadge(binding.tvAccStatus, accOn)
        binding.btnEnableAccessibility.text = if (accOn) getString(R.string.btn_manage) else getString(R.string.btn_activate)

        updateBadge(binding.tvAdminStatus, adminOn)
        binding.btnEnableAdmin.text = if (adminOn) getString(R.string.btn_disable) else getString(R.string.btn_activate)

        val activeModules = listOf(vpnOn, accOn, adminOn).count { it }
        val percent = when (activeModules) {
            3 -> 100
            2 -> 67
            1 -> 34
            else -> 0
        }
        binding.progressShield.setProgress(percent, true)
        binding.tvShieldPercent.text = "$percent%"
        binding.tvOverallShield.text = when (activeModules) {
            3 -> getString(R.string.shield_max)
            1, 2 -> getString(R.string.shield_partial)
            else -> getString(R.string.shield_off)
        }

        binding.btnQuickLang.text = if (prefs.languageCode == "en") "مصري" else "EN"
        binding.tvBlockedCounter.text = prefs.blockedCount.toString()
        binding.tvBlurredCounter.text = prefs.blurredCount.toString()
    }

    private fun updateBadge(badge: android.widget.TextView, active: Boolean) {
        if (active) {
            badge.text = getString(R.string.status_active)
            badge.setTextColor(ContextCompat.getColor(this, R.color.accent_emerald))
            badge.setBackgroundResource(R.drawable.bg_badge_active)
        } else {
            badge.text = getString(R.string.status_inactive)
            badge.setTextColor(ContextCompat.getColor(this, R.color.accent_amber))
            badge.setBackgroundResource(R.drawable.bg_badge_inactive)
        }
    }

    private fun isDeviceAdminActive(): Boolean = dpm.isAdminActive(adminComponent)

    private fun showPinVerifyDialog(onSuccess: () -> Unit) {
        val view = layoutInflater.inflate(R.layout.dialog_pin, null)
        val input = view.findViewById<EditText>(R.id.etPinInput)
        AlertDialog.Builder(this)
            .setTitle(R.string.pin_dialog_title)
            .setView(view)
            .setPositiveButton(R.string.ok) { _, _ ->
                if (prefs.verifyPin(input.text.toString())) {
                    onSuccess()
                } else {
                    Toast.makeText(this, R.string.pin_wrong, Toast.LENGTH_SHORT).show()
                }
            }
            .setNegativeButton(R.string.cancel, null)
            .show()
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                notifPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
            }
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/proteccion/app/SettingsActivity.kt
package com.proteccion.app

import android.os.Bundle
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat
import com.proteccion.app.databinding.ActivitySettingsBinding

class SettingsActivity : AppCompatActivity() {

    private lateinit var binding: ActivitySettingsBinding
    private lateinit var prefs: PrefsManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivitySettingsBinding.inflate(layoutInflater)
        setContentView(binding.root)

        prefs = PrefsManager(this)
        setSupportActionBar(binding.toolbar)
        supportActionBar?.setDisplayHomeAsUpEnabled(true)
        supportActionBar?.title = getString(R.string.settings_title)

        loadValues()
        setupListeners()
    }

    private fun loadValues() {
        binding.switchAutoBlur.isChecked = prefs.isAutoBlurEnabled
        binding.switchXStrict.isChecked = prefs.isXStrictEnabled
        binding.switchAntiBypass.isChecked = prefs.isAntiBypassDnsEnabled
        binding.switchAntiTamper.isChecked = prefs.isAntiTamperEnabled

        when (prefs.blurSensitivity) {
            0 -> binding.rbNormal.isChecked = true
            2 -> binding.rbMax.isChecked = true
            else -> binding.rbStrict.isChecked = true
        }

        when (prefs.upstreamDns) {
            "94.140.14.15" -> binding.rbDnsAdguard.isChecked = true
            else -> binding.rbDnsCloudflare.isChecked = true
        }

        if (prefs.languageCode == "en") {
            binding.rbLangEn.isChecked = true
        } else {
            binding.rbLangAr.isChecked = true
        }
        updateCustomDomainsCount()
    }

    private fun setupListeners() {
        binding.switchAutoBlur.setOnCheckedChangeListener { _, checked ->
            prefs.isAutoBlurEnabled = checked
        }
        binding.switchXStrict.setOnCheckedChangeListener { _, checked ->
            prefs.isXStrictEnabled = checked
        }
        binding.switchAntiBypass.setOnCheckedChangeListener { _, checked ->
            prefs.isAntiBypassDnsEnabled = checked
        }
        binding.switchAntiTamper.setOnCheckedChangeListener { _, checked ->
            prefs.isAntiTamperEnabled = checked
        }

        binding.rgSensitivity.setOnCheckedChangeListener { _, checkedId ->
            prefs.blurSensitivity = when (checkedId) {
                R.id.rbNormal -> 0
                R.id.rbMax -> 2
                else -> 1
            }
        }

        binding.rgDnsProvider.setOnCheckedChangeListener { _, checkedId ->
            prefs.upstreamDns = when (checkedId) {
                R.id.rbDnsAdguard -> "94.140.14.15"
                else -> "1.1.1.3"
            }
        }

        binding.rgLanguage.setOnCheckedChangeListener { _, checkedId ->
            val targetLang = if (checkedId == R.id.rbLangEn) "en" else "ar-EG"
            if (prefs.languageCode != targetLang) {
                prefs.languageCode = targetLang
                AppCompatDelegate.setApplicationLocales(
                    LocaleListCompat.forLanguageTags(targetLang)
                )
            }
        }

        binding.btnSetPin.setOnClickListener {
            val view = layoutInflater.inflate(R.layout.dialog_pin, null)
            val input = view.findViewById<EditText>(R.id.etPinInput)
            AlertDialog.Builder(this)
                .setTitle(R.string.set_pin_title)
                .setView(view)
                .setPositiveButton(R.string.save) { _, _ ->
                    val pin = input.text.toString().trim()
                    if (pin.length >= 4) {
                        prefs.setPin(pin)
                        Toast.makeText(this, R.string.pin_saved, Toast.LENGTH_SHORT).show()
                    } else {
                        Toast.makeText(this, R.string.pin_too_short, Toast.LENGTH_SHORT).show()
                    }
                }
                .setNegativeButton(R.string.cancel, null)
                .show()
        }

        binding.btnAddDomain.setOnClickListener {
            val domain = binding.etCustomDomain.text.toString().trim().lowercase()
            if (domain.contains(".")) {
                val updated = prefs.customBlockedDomains.toMutableSet().apply { add(domain) }
                prefs.customBlockedDomains = updated
                binding.etCustomDomain.text?.clear()
                updateCustomDomainsCount()
                Toast.makeText(this, R.string.domain_added, Toast.LENGTH_SHORT).show()
            } else {
                Toast.makeText(this, R.string.domain_invalid, Toast.LENGTH_SHORT).show()
            }
        }
    }

    private fun updateCustomDomainsCount() {
        val count = prefs.customBlockedDomains.size
        binding.tvCustomDomainsCount.text = getString(R.string.custom_domains_count, count)
    }

    override fun onSupportNavigateUp(): Boolean {
        finish()
        return true
    }
}
EOF
