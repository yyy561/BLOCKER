#!/usr/bin/env bash
# PROTECCION_V2
set -e

cat << 'EOF' > app/src/main/java/com/blocker/app/FemaleDetector.kt
package com.blocker.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Rect
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min

class FemaleDetector(context: Context) {

    data class Detection(val rect: Rect, val score: Float)

    private var interpreter: Interpreter? = null
    private var inputSize = 192
    private var numAnchors = 2268
    private var numCols = 7

    val isModelLoaded: Boolean
        get() = interpreter != null

    init {
        try {
            val afd = context.assets.openFd("gender_detection.tflite")
            FileInputStream(afd.fileDescriptor).use { fis ->
                val channel = fis.channel
                val mapped = channel.map(
                    FileChannel.MapMode.READ_ONLY,
                    afd.startOffset,
                    afd.declaredLength
                )
                val options = Interpreter.Options().apply { setNumThreads(4) }
                val interp = Interpreter(mapped, options)
                val inShape = interp.getInputTensor(0).shape()
                if (inShape.size >= 3) inputSize = inShape[1]
                val outShape = interp.getOutputTensor(0).shape()
                if (outShape.size >= 3) {
                    numAnchors = outShape[1]
                    numCols = outShape[2]
                }
                interpreter = interp
            }
            afd.close()
        } catch (_: Exception) {
            interpreter = null
        }
    }

    @Synchronized
    fun detectFemales(
        frame: Bitmap,
        screenWidth: Int,
        screenHeight: Int,
        sensitivity: Int
    ): List<Rect> {
        val interp = interpreter ?: return emptyList()
        val scaled = Bitmap.createScaledBitmap(frame, inputSize, inputSize, true)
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
        if (scaled != frame) scaled.recycle()

        val output = Array(1) { Array(numAnchors) { FloatArray(numCols) } }
        interp.run(buffer, output)
        val rows = output[0]

        val confThreshold = when (sensitivity) {
            0 -> 0.48f
            2 -> 0.28f
            else -> 0.36f
        }

        // Check coordinate scale (normalized 0..1 vs pixel 0..inputSize)
        var maxCoord = 0f
        for (i in 0 until min(numAnchors, 120)) {
            maxCoord = max(maxCoord, rows[i][0])
            maxCoord = max(maxCoord, rows[i][1])
        }
        val isNormalized = maxCoord <= 1.5f

        val candidates = ArrayList<Detection>()
        for (i in 0 until numAnchors) {
            val row = rows[i]
            val rawObj = row[4]
            val obj = if (rawObj < 0f || rawObj > 1f) sigmoid(rawObj) else rawObj
            if (obj < 0.20f) continue

            val rawMale = row[5]
            val rawFemale = row[6]
            val maleProb = if (rawMale < 0f || rawMale > 1f) sigmoid(rawMale) else rawMale
            val femaleProb = if (rawFemale < 0f || rawFemale > 1f) sigmoid(rawFemale) else rawFemale

            val femaleScore = obj * femaleProb
            val maleScore = obj * maleProb
            if (femaleScore >= confThreshold && femaleScore >= maleScore * 0.92f) {
                val scaleX = if (isNormalized) screenWidth.toFloat() else screenWidth.toFloat() / inputSize
                val scaleY = if (isNormalized) screenHeight.toFloat() else screenHeight.toFloat() / inputSize

                val cx = row[0] * scaleX
                val cy = row[1] * scaleY
                val w = row[2] * scaleX
                val h = row[3] * scaleY

                if (w < 40f || h < 40f) continue

                val left = (cx - w * 0.58f).toInt().coerceIn(0, screenWidth - 1)
                val right = (cx + w * 0.58f).toInt().coerceIn(left + 1, screenWidth)
                val top = (cy - h * 0.55f).toInt().coerceIn(0, screenHeight - 1)
                val bottom = (cy + h * 0.72f).toInt().coerceIn(top + 1, screenHeight)

                candidates.add(Detection(Rect(left, top, right, bottom), femaleScore))
            }
        }

        return applyNms(candidates, 0.45f).map { it.rect }
    }

    private fun applyNms(boxes: List<Detection>, iouThreshold: Float): List<Detection> {
        if (boxes.isEmpty()) return emptyList()
        val sorted = boxes.sortedByDescending { it.score }
        val kept = ArrayList<Detection>()
        val suppressed = BooleanArray(sorted.size)

        for (i in sorted.indices) {
            if (suppressed[i]) continue
            val a = sorted[i]
            kept.add(a)
            for (j in i + 1 until sorted.size) {
                if (!suppressed[j] && iou(a.rect, sorted[j].rect) > iouThreshold) {
                    suppressed[j] = true
                }
            }
        }
        return kept
    }

    private fun iou(a: Rect, b: Rect): Float {
        val interLeft = max(a.left, b.left)
        val interTop = max(a.top, b.top)
        val interRight = min(a.right, b.right)
        val interBottom = min(a.bottom, b.bottom)
        if (interRight <= interLeft || interBottom <= interTop) return 0f
        val interArea = (interRight - interLeft).toFloat() * (interBottom - interTop).toFloat()
        val areaA = a.width().toFloat() * a.height().toFloat()
        val areaB = b.width().toFloat() * b.height().toFloat()
        return interArea / (areaA + areaB - interArea + 1e-6f)
    }

    private fun sigmoid(x: Float): Float = (1.0f / (1.0f + exp(-x)))

    fun close() {
        try {
            interpreter?.close()
        } catch (_: Exception) {
        }
        interpreter = null
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/NsfwClassifier.kt
package com.blocker.app

import android.content.Context
import android.graphics.Bitmap
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel

class NsfwClassifier(context: Context) {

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
    fun isExplicit(bitmap: Bitmap, sensitivity: Int): Boolean {
        val interp = interpreter ?: return false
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
            0 -> Triple(0.55f, 0.55f, 0.70f)
            2 -> Triple(0.28f, 0.28f, 0.38f)
            else -> Triple(0.42f, 0.42f, 0.52f)
        }

        val safeDominant = (neutral + drawings) > 0.70f && porn < 0.25f && hentai < 0.25f
        return !safeDominant && (porn >= pornThresh || hentai >= hentaiThresh || sexy >= sexyThresh)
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

cat << 'EOF' > app/src/main/java/com/blocker/app/OverlayBlurManager.kt
package com.blocker.app

import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Rect
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout

class OverlayBlurManager(
    private val context: Context,
    private val preferAppOverlay: Boolean
) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private val pool = mutableListOf<View>()
    private var activeCount = 0
    private var blackoutView: View? = null

    fun showSolidOverlays(rects: List<Rect>, solidBlack: Boolean) {
        val filtered = rects.filter { it.width() >= 60 && it.height() >= 60 }.take(12)
        val overlayType = resolveOverlayType() ?: return

        // Reuse existing pooled views via updateViewLayout to avoid flicker on video playback
        for (i in filtered.indices) {
            val rect = filtered[i]
            val params = WindowManager.LayoutParams(
                rect.width(),
                rect.height(),
                overlayType,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                PixelFormat.OPAQUE
            ).apply {
                gravity = Gravity.TOP or Gravity.START
                x = rect.left
                y = rect.top
            }

            if (i < activeCount) {
                val view = pool[i]
                applyCoverStyle(view, solidBlack)
                try {
                    windowManager.updateViewLayout(view, params)
                } catch (_: Exception) {
                }
            } else {
                val view = createCoverView(solidBlack)
                try {
                    windowManager.addView(view, params)
                    pool.add(view)
                    activeCount++
                } catch (_: Exception) {
                }
            }
        }

        while (activeCount > filtered.size) {
            val lastIdx = activeCount - 1
            val v = pool.removeAt(lastIdx)
            try {
                windowManager.removeViewImmediate(v)
            } catch (_: Exception) {
            }
            activeCount--
        }
    }

    fun clearOverlays() {
        for (v in pool) {
            try {
                windowManager.removeViewImmediate(v)
            } catch (_: Exception) {
            }
        }
        pool.clear()
        activeCount = 0
    }

    fun showBlackoutFlash(durationMs: Long = 1300L) {
        val overlayType = resolveOverlayType() ?: return
        removeBlackout()

        val view = FrameLayout(context).apply {
            setBackgroundColor(Color.BLACK)
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.OPAQUE
        )
        try {
            windowManager.addView(view, params)
            blackoutView = view
            mainHandler.postDelayed({ removeBlackout() }, durationMs)
        } catch (_: Exception) {
        }
    }

    private fun removeBlackout() {
        val v = blackoutView ?: return
        try {
            windowManager.removeViewImmediate(v)
        } catch (_: Exception) {
        }
        blackoutView = null
    }

    private fun resolveOverlayType(): Int? {
        if (preferAppOverlay) {
            return if (Settings.canDrawOverlays(context)) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                } else {
                    @Suppress("DEPRECATION")
                    WindowManager.LayoutParams.TYPE_PHONE
                }
            } else {
                null
            }
        }
        return WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY
    }

    private fun createCoverView(solidBlack: Boolean): View {
        val view = FrameLayout(context)
        applyCoverStyle(view, solidBlack)
        return view
    }

    private fun applyCoverStyle(view: View, solidBlack: Boolean) {
        if (solidBlack) {
            view.setBackgroundColor(Color.BLACK)
        } else {
            view.background = GradientDrawable().apply {
                setColor(Color.argb(252, 7, 11, 20))
                cornerRadius = 18f
                setStroke(2, Color.argb(180, 16, 185, 129))
            }
        }
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlockerScreenGuardService.kt
package com.blocker.app

import android.app.Activity
import android.app.Notification
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.graphics.Rect
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import androidx.core.content.IntentCompat
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

class BlockerScreenGuardService : Service() {

    companion object {
        const val ACTION_START = "com.blocker.app.GUARD_START"
        const val ACTION_STOP = "com.blocker.app.GUARD_STOP"
        const val EXTRA_RESULT_CODE = "result_code"
        const val EXTRA_RESULT_DATA = "result_data"
        private const val NOTIFICATION_ID = 2002

        @Volatile
        var isRunning: Boolean = false
            private set
    }

    private lateinit var prefs: PrefsManager
    private lateinit var femaleDetector: FemaleDetector
    private lateinit var nsfwClassifier: NsfwClassifier
    private lateinit var overlayManager: OverlayBlurManager
    private lateinit var powerManager: PowerManager

    private var mediaProjection: MediaProjection? = null
    private var virtualDisplay: VirtualDisplay? = null
    private var imageReader: ImageReader? = null

    private val mainHandler = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val running = AtomicBoolean(false)
    private var captureWidth = 360
    private var captureHeight = 800
    private var screenWidth = 720
    private var screenHeight = 1600

    override fun onCreate() {
        super.onCreate()
        prefs = PrefsManager(this)
        femaleDetector = FemaleDetector(this)
        nsfwClassifier = NsfwClassifier(this)
        overlayManager = OverlayBlurManager(this, preferAppOverlay = true)
        powerManager = getSystemService(PowerManager::class.java)

        val dm = resources.displayMetrics
        screenWidth = dm.widthPixels
        screenHeight = dm.heightPixels
        captureWidth = (screenWidth / 2).coerceAtLeast(320)
        captureHeight = (screenHeight / 2).coerceAtLeast(480)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopGuard()
            return START_NOT_STICKY
        }

        val resultCode = intent?.getIntExtra(EXTRA_RESULT_CODE, Activity.RESULT_CANCELED)
            ?: Activity.RESULT_CANCELED
        val resultData = intent?.let {
            IntentCompat.getParcelableExtra(it, EXTRA_RESULT_DATA, Intent::class.java)
        }

        if (resultCode != Activity.RESULT_OK || resultData == null) {
            stopSelf()
            return START_NOT_STICKY
        }

        startGuard(resultCode, resultData)
        return START_STICKY
    }

    private fun startGuard(resultCode: Int, data: Intent) {
        if (running.getAndSet(true)) return

        val notification = buildNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }

        val mpm = getSystemService(MediaProjectionManager::class.java)
        val projection = mpm.getMediaProjection(resultCode, data)
        if (projection == null) {
            stopGuard()
            return
        }

        projection.registerCallback(object : MediaProjection.Callback() {
            override fun onStop() {
                stopGuard()
            }
        }, mainHandler)

        mediaProjection = projection
        imageReader = ImageReader.newInstance(captureWidth, captureHeight, PixelFormat.RGBA_8888, 2)
        virtualDisplay = projection.createVirtualDisplay(
            "BlockerLiveGuard",
            captureWidth,
            captureHeight,
            resources.displayMetrics.densityDpi / 2,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader!!.surface,
            null,
            mainHandler
        )

        isRunning = true
        worker.execute { scanLoop() }
    }

    private fun scanLoop() {
        while (running.get()) {
            try {
                if (!powerManager.isInteractive ||
                    BlockerAccessibilityService.currentForegroundPackage == packageName ||
                    (!prefs.isFemaleBlurEnabled && !prefs.isNsfwBlurEnabled)
                ) {
                    mainHandler.post { overlayManager.clearOverlays() }
                    Thread.sleep(300)
                    continue
                }

                val frame = grabFrame()
                if (frame != null) {
                    val sensitivity = prefs.blurSensitivity
                    val solidBlack = prefs.isSolidBlackCover
                    val rects = ArrayList<Rect>()

                    if (prefs.isFemaleBlurEnabled && femaleDetector.isModelLoaded) {
                        rects.addAll(
                            femaleDetector.detectFemales(frame, screenWidth, screenHeight, sensitivity)
                        )
                    }

                    if (prefs.isNsfwBlurEnabled && nsfwClassifier.isModelLoaded) {
                        if (nsfwClassifier.isExplicit(frame, sensitivity)) {
                            rects.add(
                                Rect(
                                    0,
                                    (screenHeight * 0.08f).toInt(),
                                    screenWidth,
                                    (screenHeight * 0.92f).toInt()
                                )
                            )
                        }
                    }

                    frame.recycle()

                    if (rects.isNotEmpty()) {
                        prefs.incrementBlurred(rects.size)
                    }
                    mainHandler.post {
                        if (running.get()) {
                            overlayManager.showSolidOverlays(rects, solidBlack)
                        }
                    }
                }
                Thread.sleep(110)
            } catch (_: InterruptedException) {
                break
            } catch (_: Exception) {
                try {
                    Thread.sleep(200)
                } catch (_: InterruptedException) {
                    break
                }
            }
        }
    }

    private fun grabFrame(): Bitmap? {
        val reader = imageReader ?: return null
        val image = reader.acquireLatestImage() ?: return null
        return try {
            val plane = image.planes[0]
            val buffer = plane.buffer
            val pixelStride = plane.pixelStride
            val rowStride = plane.rowStride
            val rowPadding = rowStride - pixelStride * captureWidth
            val paddedBmp = Bitmap.createBitmap(
                captureWidth + rowPadding / pixelStride,
                captureHeight,
                Bitmap.Config.ARGB_8888
            )
            paddedBmp.copyPixelsFromBuffer(buffer)
            if (rowPadding == 0) {
                paddedBmp
            } else {
                Bitmap.createBitmap(paddedBmp, 0, 0, captureWidth, captureHeight).also {
                    paddedBmp.recycle()
                }
            }
        } catch (_: Exception) {
            null
        } finally {
            image.close()
        }
    }

    private fun buildNotification(): Notification {
        val openIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(this, BlockerApp.CHANNEL_GUARD_ID)
            .setContentTitle(getString(R.string.guard_notif_title))
            .setContentText(getString(R.string.guard_notif_desc))
            .setSmallIcon(R.drawable.ic_shield_mono)
            .setContentIntent(openIntent)
            .setOngoing(true)
            .build()
    }

    private fun stopGuard() {
        if (!running.getAndSet(false) && !isRunning) {
            stopSelf()
            return
        }
        isRunning = false
        mainHandler.post { overlayManager.clearOverlays() }
        try {
            virtualDisplay?.release()
            imageReader?.close()
            mediaProjection?.stop()
        } catch (_: Exception) {
        }
        virtualDisplay = null
        imageReader = null
        mediaProjection = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        running.set(false)
        isRunning = false
        mainHandler.post { overlayManager.clearOverlays() }
        femaleDetector.close()
        nsfwClassifier.close()
        worker.shutdownNow()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlockerAccessibilityService.kt
package com.blocker.app

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Toast

class BlockerAccessibilityService : AccessibilityService() {

    companion object {
        @Volatile
        var isServiceRunning: Boolean = false
            private set

        @Volatile
        var currentForegroundPackage: String = ""
            private set

        private val SEARCH_GUARD_PACKAGES = setOf(
            "com.twitter.android",
            "com.twitter.android.lite",
            "com.zhiliaoapp.musically",
            "com.ss.android.ugc.trill",
            "com.instagram.android",
            "com.android.chrome",
            "com.brave.browser",
            "com.microsoft.emmx",
            "com.google.android.googlequicksearchbox",
            "com.google.android.youtube",
            "org.telegram.messenger",
            "com.reddit.frontpage"
        )
    }

    private lateinit var prefs: PrefsManager
    private lateinit var blocklist: BlocklistManager
    private lateinit var overlayManager: OverlayBlurManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private var lastSearchBlockTime = 0L

    override fun onServiceConnected() {
        super.onServiceConnected()
        isServiceRunning = true
        prefs = PrefsManager(this)
        blocklist = BlocklistManager(this)
        overlayManager = OverlayBlurManager(this, preferAppOverlay = false)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val pkg = event.packageName?.toString() ?: return
        if (pkg != "com.android.systemui") {
            currentForegroundPackage = pkg
        }

        // 1) Anti-tamper guard for Settings / Uninstall / Device Admin
        if (prefs.isAntiTamperEnabled && prefs.hasPin() && !prefs.isTemporarilyUnlocked()) {
            if (pkg == "com.android.settings" ||
                pkg == "com.google.android.packageinstaller" ||
                pkg == "com.android.packageinstaller"
            ) {
                if (isSensitiveBlockerSettingsScreen(rootInActiveWindow)) {
                    launchPinChallenge(null)
                    return
                }
            }
        }

        // 2) Locked App Blocker (X, TikTok, Instagram, etc.)
        if (pkg != packageName && prefs.lockedAppPackages.contains(pkg) && !prefs.isTemporarilyUnlocked()) {
            performGlobalAction(GLOBAL_ACTION_HOME)
            launchPinChallenge(pkg)
            return
        }

        // 3) Instant Explicit Search & Keyword Blocker across X, TikTok, IG, Browsers
        if (prefs.isSearchGuardEnabled && SEARCH_GUARD_PACKAGES.contains(pkg)) {
            val now = System.currentTimeMillis()
            if (now - lastSearchBlockTime < 1500L) return

            val eventText = event.text?.joinToString(" ") ?: ""
            if (blocklist.containsExplicitKeyword(eventText) ||
                hasExplicitTextInTree(rootInActiveWindow, 0)
            ) {
                lastSearchBlockTime = now
                prefs.incrementBlockedSearch()
                mainHandler.post {
                    overlayManager.showBlackoutFlash(1400L)
                    Toast.makeText(this, R.string.search_blocked_toast, Toast.LENGTH_SHORT).show()
                }
                performGlobalAction(GLOBAL_ACTION_BACK)
            }
        }
    }

    private fun hasExplicitTextInTree(node: AccessibilityNodeInfo?, depth: Int): Boolean {
        if (node == null || depth > 8) return false
        val cls = node.className?.toString() ?: ""
        val t = node.text?.toString() ?: ""
        val desc = node.contentDescription?.toString() ?: ""

        if ((cls.contains("EditText", ignoreCase = true) || t.length in 2..120) &&
            (blocklist.containsExplicitKeyword(t) || blocklist.containsExplicitKeyword(desc))
        ) {
            return true
        }

        for (i in 0 until node.childCount) {
            if (hasExplicitTextInTree(node.getChild(i), depth + 1)) return true
        }
        return false
    }

    private fun isSensitiveBlockerSettingsScreen(root: AccessibilityNodeInfo?): Boolean {
        if (root == null) return false
        val texts = mutableListOf<String>()
        gatherTexts(root, texts, 0)
        val joined = texts.joinToString(" ").lowercase()

        val mentionsApp = joined.contains("blocker")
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

    private fun launchPinChallenge(lockedPkg: String?) {
        val intent = Intent(this, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            putExtra("require_pin_unlock", true)
            if (lockedPkg != null) putExtra("locked_pkg", lockedPkg)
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
        super.onDestroy()
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlockerAdminReceiver.kt
package com.blocker.app

import android.app.admin.DeviceAdminReceiver
import android.content.Context
import android.content.Intent

class BlockerAdminReceiver : DeviceAdminReceiver() {
    override fun onDisableRequested(context: Context, intent: Intent): CharSequence {
        return context.getString(R.string.admin_disable_warning)
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BootReceiver.kt
package com.blocker.app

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
            val vpnIntent = Intent(context, BlockerVpnService::class.java).apply {
                action = BlockerVpnService.ACTION_START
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
