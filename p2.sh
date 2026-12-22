#!/usr/bin/env bash
set -e

cat << 'EOF' > app/src/main/java/com/blocker/app/PersonAndFemaleDetector.kt
package com.blocker.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Rect
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import org.tensorflow.lite.DataType
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel
import java.util.concurrent.TimeUnit
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min

class PersonAndFemaleDetector(context: Context) {

    private data class TrackedBox(
        val rect: Rect,
        val vx: Float,
        val vy: Float,
        val timestampMs: Long
    )

    private data class ScoredBox(val rect: Rect, val score: Float)

    private var personInterpreter: Interpreter? = null
    private var personInputSize = 300
    private var personInputType = DataType.UINT8
    private var personByteBuffer: ByteBuffer? = null
    private var personPixels = IntArray(300 * 300)

    private var yoloGenderInterpreter: Interpreter? = null
    private var yoloInputSize = 192
    private var yoloInputType = DataType.FLOAT32
    private var yoloByteBuffer: ByteBuffer? = null
    private var yoloPixels = IntArray(192 * 192)

    private var genderInterpreter: Interpreter? = null
    private var genderInputSize = 128
    private var genderInputType = DataType.FLOAT32
    private var genderByteBuffer: ByteBuffer? = null
    private var genderPixels = IntArray(128 * 128)

    private val faceDetector = FaceDetection.getClient(
        FaceDetectorOptions.Builder()
            .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_FAST)
            .setMinFaceSize(0.05f)
            .build()
    )

    private var lastTrackedBoxes: List<TrackedBox> = emptyList()

    val isReady: Boolean
        get() = yoloGenderInterpreter != null || genderInterpreter != null || personInterpreter != null

    init {
        personInterpreter = loadInterpreter(context, "person_detector.tflite")?.also { interp ->
            val inTensor = interp.getInputTensor(0)
            val shape = inTensor.shape()
            if (shape.size >= 3) personInputSize = shape[1]
            personInputType = inTensor.dataType()
            val bpp = if (personInputType == DataType.UINT8) 1 else 4
            personByteBuffer = ByteBuffer.allocateDirect(bpp * personInputSize * personInputSize * 3)
                .apply { order(ByteOrder.nativeOrder()) }
            personPixels = IntArray(personInputSize * personInputSize)
        }

        yoloGenderInterpreter = loadInterpreter(context, "gender_detection.tflite")?.also { interp ->
            val inTensor = interp.getInputTensor(0)
            val shape = inTensor.shape()
            if (shape.size >= 3) yoloInputSize = shape[1]
            yoloInputType = inTensor.dataType()
            val bpp = if (yoloInputType == DataType.UINT8) 1 else 4
            yoloByteBuffer = ByteBuffer.allocateDirect(bpp * yoloInputSize * yoloInputSize * 3)
                .apply { order(ByteOrder.nativeOrder()) }
            yoloPixels = IntArray(yoloInputSize * yoloInputSize)
        }

        genderInterpreter = loadInterpreter(context, "gender_model.tflite")?.also { interp ->
            val inTensor = interp.getInputTensor(0)
            val shape = inTensor.shape()
            if (shape.size >= 3) genderInputSize = shape[1]
            genderInputType = inTensor.dataType()
            val bpp = if (genderInputType == DataType.UINT8) 1 else 4
            genderByteBuffer = ByteBuffer.allocateDirect(bpp * genderInputSize * genderInputSize * 3)
                .apply { order(ByteOrder.nativeOrder()) }
            genderPixels = IntArray(genderInputSize * genderInputSize)
        }
    }

    private fun loadInterpreter(context: Context, assetName: String): Interpreter? {
        return try {
            val afd = context.assets.openFd(assetName)
            FileInputStream(afd.fileDescriptor).use { fis ->
                val mapped = fis.channel.map(
                    FileChannel.MapMode.READ_ONLY,
                    afd.startOffset,
                    afd.declaredLength
                )
                val options = Interpreter.Options().apply {
                    setNumThreads(4)
                    setUseXNNPACK(true)
                }
                Interpreter(mapped, options)
            }.also { afd.close() }
        } catch (_: Exception) {
            null
        }
    }

    @Synchronized
    fun detectFemaleCovers(
        frame: Bitmap,
        screenWidth: Int,
        screenHeight: Int,
        sensitivity: Int
    ): List<Rect> {
        val now = System.currentTimeMillis()
        val personBoxes = detectPersons(frame, screenWidth, screenHeight, sensitivity)
        val yoloFemaleHeads = detectFemalesYolo(frame, screenWidth, screenHeight, sensitivity)

        val covers = ArrayList<Rect>()
        val usedPersonIndices = HashSet<Int>()

        // 1) Fast direct YOLO female detections (works even when side-profile or moving fast)
        for (headRect in yoloFemaleHeads) {
            val matchedIdx = findBestContainingPerson(headRect, personBoxes)
            if (matchedIdx != -1) {
                usedPersonIndices.add(matchedIdx)
                covers.add(padForMotion(personBoxes[matchedIdx], screenWidth, screenHeight, 0.12f))
            } else {
                covers.add(expandFaceToBody(headRect, screenWidth, screenHeight))
            }
        }

        // 2) Secondary ML Kit face + optional face-gender classifier
        if (genderInterpreter != null) {
            val faces = detectFaces(frame, screenWidth, screenHeight)
            val femaleThresh = when (sensitivity) {
                0 -> 0.60f
                2 -> 0.40f
                else -> 0.48f
            }
            for (faceRect in faces) {
                val femaleProb = classifyFemaleFace(frame, faceRect, screenWidth, screenHeight)
                if (femaleProb >= femaleThresh) {
                    val matchedIdx = findBestContainingPerson(faceRect, personBoxes)
                    if (matchedIdx != -1) {
                        usedPersonIndices.add(matchedIdx)
                        covers.add(padForMotion(personBoxes[matchedIdx], screenWidth, screenHeight, 0.12f))
                    } else {
                        covers.add(expandFaceToBody(faceRect, screenWidth, screenHeight))
                    }
                }
            }
        }

        // 3) Spatial continuity: if a person box overlaps a recently-confirmed female track, keep covering her full body
        for (i in personBoxes.indices) {
            if (usedPersonIndices.contains(i)) continue
            val p = personBoxes[i]
            val matchesRecent = lastTrackedBoxes.any { tracked ->
                now - tracked.timestampMs <= 550L && iou(p, tracked.rect) >= 0.22f
            }
            if (matchesRecent) {
                usedPersonIndices.add(i)
                covers.add(padForMotion(p, screenWidth, screenHeight, 0.12f))
            }
        }

        // 4) Strict fallback if both gender models missing and max sensitivity selected
        if (yoloGenderInterpreter == null && genderInterpreter == null && sensitivity == 2) {
            for (p in personBoxes) {
                covers.add(padForMotion(p, screenWidth, screenHeight, 0.10f))
            }
        }

        val merged = mergeOverlapping(covers)
        if (merged.isNotEmpty()) {
            lastTrackedBoxes = merged.map { cur ->
                val prev = findClosestPrev(cur, lastTrackedBoxes)
                val dt = if (prev != null) (now - prev.timestampMs).coerceAtLeast(16L) else 0L
                val vx = if (prev != null && dt in 16L..350L) {
                    (cur.centerX() - prev.rect.centerX()) / dt.toFloat()
                } else 0f
                val vy = if (prev != null && dt in 16L..350L) {
                    (cur.centerY() - prev.rect.centerY()) / dt.toFloat()
                } else 0f
                TrackedBox(cur, vx, vy, now)
            }
            return merged
        }

        // 5) Fast motion persistence with velocity prediction (up to 280ms)
        val extrapolated = ArrayList<Rect>()
        val kept = ArrayList<TrackedBox>()
        for (tb in lastTrackedBoxes) {
            val dt = now - tb.timestampMs
            if (dt <= 280L) {
                val dx = (tb.vx * dt * 0.65f).toInt()
                val dy = (tb.vy * dt * 0.65f).toInt()
                val moved = Rect(
                    (tb.rect.left + dx).coerceIn(0, screenWidth - 1),
                    (tb.rect.top + dy).coerceIn(0, screenHeight - 1),
                    (tb.rect.right + dx).coerceIn(1, screenWidth),
                    (tb.rect.bottom + dy).coerceIn(1, screenHeight)
                )
                extrapolated.add(moved)
                kept.add(tb)
            }
        }
        lastTrackedBoxes = kept
        return extrapolated
    }

    private fun detectFemalesYolo(
        frame: Bitmap,
        screenW: Int,
        screenH: Int,
        sensitivity: Int
    ): List<Rect> {
        val interp = yoloGenderInterpreter ?: return emptyList()
        val buf = yoloByteBuffer ?: return emptyList()

        val scaled = if (frame.width == yoloInputSize && frame.height == yoloInputSize) {
            frame
        } else {
            Bitmap.createScaledBitmap(frame, yoloInputSize, yoloInputSize, false)
        }
        buf.rewind()
        scaled.getPixels(yoloPixels, 0, yoloInputSize, 0, 0, yoloInputSize, yoloInputSize)
        if (scaled !== frame) scaled.recycle()

        val isUint8 = yoloInputType == DataType.UINT8
        for (pixel in yoloPixels) {
            val r = (pixel shr 16) and 0xFF
            val g = (pixel shr 8) and 0xFF
            val b = pixel and 0xFF
            if (isUint8) {
                buf.put(r.toByte())
                buf.put(g.toByte())
                buf.put(b.toByte())
            } else {
                buf.putFloat(r / 255.0f)
                buf.putFloat(g / 255.0f)
                buf.putFloat(b / 255.0f)
            }
        }

        val outShape = interp.getOutputTensor(0).shape()
        val numBoxes = if (outShape.size >= 2) outShape[1] else 2268
        val numAttrs = if (outShape.size >= 3) outShape[2] else 7
        val output = Array(1) { Array(numBoxes) { FloatArray(numAttrs) } }
        interp.run(buf, output)

        val minConf = when (sensitivity) {
            0 -> 0.48f
            2 -> 0.27f
            else -> 0.36f
        }

        val candidates = ArrayList<ScoredBox>()
        val rows = output[0]
        for (i in 0 until numBoxes) {
            val row = rows[i]
            if (numAttrs < 7) continue
            val obj = normalizeProb(row[4])
            if (obj < minConf * 0.7f) continue

            val maleP = normalizeProb(row[5])
            val femaleP = normalizeProb(row[6])
            val femaleConf = obj * femaleP
            if (femaleConf < minConf) continue
            if (sensitivity < 2 && femaleP < maleP * 0.90f) continue

            val rx = row[0]
            val ry = row[1]
            val rw = row[2]
            val rh = row[3]
            val isNormalized = rx <= 1.5f && ry <= 1.5f && rw <= 1.5f && rh <= 1.5f
            val normX = if (isNormalized) rx else rx / yoloInputSize.toFloat()
            val normY = if (isNormalized) ry else ry / yoloInputSize.toFloat()
            val normW = if (isNormalized) rw else rw / yoloInputSize.toFloat()
            val normH = if (isNormalized) rh else rh / yoloInputSize.toFloat()

            val left = ((normX - normW * 0.5f) * screenW).toInt().coerceIn(0, screenW - 1)
            val top = ((normY - normH * 0.5f) * screenH).toInt().coerceIn(0, screenH - 1)
            val right = ((normX + normW * 0.5f) * screenW).toInt().coerceIn(left + 1, screenW)
            val bottom = ((normY + normH * 0.5f) * screenH).toInt().coerceIn(top + 1, screenH)

            if (right - left >= 16 && bottom - top >= 16) {
                candidates.add(ScoredBox(Rect(left, top, right, bottom), femaleConf))
            }
        }
        return nms(candidates, 0.45f)
    }

    private fun normalizeProb(v: Float): Float =
        if (v < 0f || v > 1f) (1f / (1f + exp(-v))) else v

    private fun nms(boxes: List<ScoredBox>, iouThresh: Float): List<Rect> {
        if (boxes.isEmpty()) return emptyList()
        val sorted = boxes.sortedByDescending { it.score }
        val kept = ArrayList<Rect>()
        for (cand in sorted) {
            val overlaps = kept.any { iou(it, cand.rect) > iouThresh }
            if (!overlaps) kept.add(cand.rect)
        }
        return kept
    }

    private fun findBestContainingPerson(headOrFace: Rect, personBoxes: List<Rect>): Int {
        var matchedIdx = -1
        var bestArea = Int.MAX_VALUE
        val cx = headOrFace.centerX()
        val cy = headOrFace.centerY()
        for (i in personBoxes.indices) {
            val p = personBoxes[i]
            val inside = cx in p.left..p.right && cy in p.top..p.bottom
            val overlaps = Rect.intersects(headOrFace, p) && iou(headOrFace, p) >= 0.08f
            if (inside || overlaps) {
                val area = p.width() * p.height()
                if (area < bestArea) {
                    matchedIdx = i
                    bestArea = area
                }
            }
        }
        return matchedIdx
    }

    private fun findClosestPrev(cur: Rect, prevs: List<TrackedBox>): TrackedBox? {
        var best: TrackedBox? = null
        var bestScore = 0.15f
        for (tb in prevs) {
            val score = iou(cur, tb.rect)
            if (score > bestScore) {
                bestScore = score
                best = tb
            }
        }
        return best
    }

    private fun iou(a: Rect, b: Rect): Float {
        val left = max(a.left, b.left)
        val top = max(a.top, b.top)
        val right = min(a.right, b.right)
        val bottom = min(a.bottom, b.bottom)
        if (right <= left || bottom <= top) return 0f
        val inter = (right - left).toFloat() * (bottom - top).toFloat()
        val union = (a.width() * a.height() + b.width() * b.height()).toFloat() - inter
        return if (union > 0f) inter / union else 0f
    }

    private fun detectFaces(frame: Bitmap, screenW: Int, screenH: Int): List<Rect> {
        return try {
            val image = InputImage.fromBitmap(frame, 0)
            val faces = Tasks.await(faceDetector.process(image), 55, TimeUnit.MILLISECONDS)
            val scaleX = screenW.toFloat() / frame.width
            val scaleY = screenH.toFloat() / frame.height
            faces.map { face ->
                val b = face.boundingBox
                Rect(
                    (b.left * scaleX).toInt().coerceIn(0, screenW - 1),
                    (b.top * scaleY).toInt().coerceIn(0, screenH - 1),
                    (b.right * scaleX).toInt().coerceIn(1, screenW),
                    (b.bottom * scaleY).toInt().coerceIn(1, screenH)
                )
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun classifyFemaleFace(
        frame: Bitmap,
        screenFaceRect: Rect,
        screenW: Int,
        screenH: Int
    ): Float {
        val interp = genderInterpreter ?: return 0f
        val buf = genderByteBuffer ?: return 0f

        val fx = (screenFaceRect.left * frame.width / screenW.toFloat()).toInt().coerceIn(0, frame.width - 2)
        val fy = (screenFaceRect.top * frame.height / screenH.toFloat()).toInt().coerceIn(0, frame.height - 2)
        val fw = (screenFaceRect.width() * frame.width / screenW.toFloat()).toInt().coerceIn(2, frame.width - fx)
        val fh = (screenFaceRect.height() * frame.height / screenH.toFloat()).toInt().coerceIn(2, frame.height - fy)

        val crop = Bitmap.createBitmap(frame, fx, fy, fw, fh)
        val scaled = if (fw == genderInputSize && fh == genderInputSize) {
            crop
        } else {
            Bitmap.createScaledBitmap(crop, genderInputSize, genderInputSize, true)
        }
        if (scaled !== crop && crop !== frame) crop.recycle()

        buf.rewind()
        scaled.getPixels(genderPixels, 0, genderInputSize, 0, 0, genderInputSize, genderInputSize)
        if (scaled !== frame) scaled.recycle()

        val isUint8 = genderInputType == DataType.UINT8
        for (pixel in genderPixels) {
            val r = (pixel shr 16) and 0xFF
            val g = (pixel shr 8) and 0xFF
            val b = pixel and 0xFF
            if (isUint8) {
                buf.put(r.toByte())
                buf.put(g.toByte())
                buf.put(b.toByte())
            } else {
                buf.putFloat(r / 255.0f)
                buf.putFloat(g / 255.0f)
                buf.putFloat(b / 255.0f)
            }
        }

        val outShape = interp.getOutputTensor(0).shape()
        val numClasses = if (outShape.size >= 2) outShape[1] else 2
        val output = Array(1) { FloatArray(numClasses) }
        interp.run(buf, output)

        return if (numClasses >= 2) output[0][1] else output[0][0]
    }

    private fun detectPersons(
        frame: Bitmap,
        screenW: Int,
        screenH: Int,
        sensitivity: Int
    ): List<Rect> {
        val interp = personInterpreter ?: return emptyList()
        val buf = personByteBuffer ?: return emptyList()

        val scaled = if (frame.width == personInputSize && frame.height == personInputSize) {
            frame
        } else {
            Bitmap.createScaledBitmap(frame, personInputSize, personInputSize, false)
        }
        buf.rewind()
        scaled.getPixels(personPixels, 0, personInputSize, 0, 0, personInputSize, personInputSize)
        if (scaled !== frame) scaled.recycle()

        val isUint8 = personInputType == DataType.UINT8
        for (pixel in personPixels) {
            val r = (pixel shr 16) and 0xFF
            val g = (pixel shr 8) and 0xFF
            val b = pixel and 0xFF
            if (isUint8) {
                buf.put(r.toByte())
                buf.put(g.toByte())
                buf.put(b.toByte())
            } else {
                buf.putFloat((r - 127.5f) / 127.5f)
                buf.putFloat((g - 127.5f) / 127.5f)
                buf.putFloat((b - 127.5f) / 127.5f)
            }
        }

        val boxes = Array(1) { Array(10) { FloatArray(4) } }
        val classes = Array(1) { FloatArray(10) }
        val scores = Array(1) { FloatArray(10) }
        val count = FloatArray(1)
        val outputs = HashMap<Int, Any>().apply {
            put(0, boxes)
            put(1, classes)
            put(2, scores)
            put(3, count)
        }
        interp.runForMultipleInputsOutputs(arrayOf(buf), outputs)

        val minScore = when (sensitivity) {
            0 -> 0.50f
            2 -> 0.34f
            else -> 0.42f
        }

        val result = ArrayList<Rect>()
        val n = count[0].toInt().coerceIn(0, 10)
        for (i in 0 until n) {
            if (classes[0][i].toInt() == 0 && scores[0][i] >= minScore) {
                val top = (boxes[0][i][0] * screenH).toInt().coerceIn(0, screenH - 1)
                val left = (boxes[0][i][1] * screenW).toInt().coerceIn(0, screenW - 1)
                val bottom = (boxes[0][i][2] * screenH).toInt().coerceIn(top + 1, screenH)
                val right = (boxes[0][i][3] * screenW).toInt().coerceIn(left + 1, screenW)
                if (right - left >= 45 && bottom - top >= 45) {
                    result.add(Rect(left, top, right, bottom))
                }
            }
        }
        return result
    }

    private fun expandFaceToBody(face: Rect, screenW: Int, screenH: Int): Rect {
        val w = face.width()
        val h = face.height()
        return Rect(
            (face.left - (w * 1.15f).toInt()).coerceIn(0, screenW - 1),
            (face.top - (h * 0.60f).toInt()).coerceIn(0, screenH - 1),
            (face.right + (w * 1.15f).toInt()).coerceIn(1, screenW),
            (face.bottom + (h * 3.10f).toInt()).coerceIn(1, screenH)
        )
    }

    private fun padForMotion(r: Rect, screenW: Int, screenH: Int, ratio: Float): Rect {
        val padX = (r.width() * ratio).toInt()
        val padY = (r.height() * ratio).toInt()
        return Rect(
            (r.left - padX).coerceIn(0, screenW - 1),
            (r.top - padY).coerceIn(0, screenH - 1),
            (r.right + padX).coerceIn(1, screenW),
            (r.bottom + padY).coerceIn(1, screenH)
        )
    }

    private fun mergeOverlapping(boxes: List<Rect>): List<Rect> {
        if (boxes.size <= 1) return boxes
        val result = ArrayList<Rect>(boxes)
        var changed = true
        while (changed) {
            changed = false
            outer@ for (i in 0 until result.size) {
                for (j in i + 1 until result.size) {
                    if (Rect.intersects(result[i], result[j])) {
                        result[i].union(result[j])
                        result.removeAt(j)
                        changed = true
                        break@outer
                    }
                }
            }
        }
        return result
    }

    fun close() {
        try {
            personInterpreter?.close()
            yoloGenderInterpreter?.close()
            genderInterpreter?.close()
            faceDetector.close()
        } catch (_: Exception) {
        }
        personInterpreter = null
        yoloGenderInterpreter = null
        genderInterpreter = null
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/NsfwClassifier.kt
package com.blocker.app

import android.content.Context
import android.graphics.Bitmap
import org.tensorflow.lite.DataType
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel

class NsfwClassifier(context: Context) {

    data class NsfwResult(val isExplicit: Boolean, val isSeverePorn: Boolean)

    private var interpreter: Interpreter? = null
    private var inputSize = 224
    private var inputType = DataType.FLOAT32
    private var buffer: ByteBuffer? = null
    private var pixels = IntArray(224 * 224)

    val isModelLoaded: Boolean
        get() = interpreter != null

    init {
        try {
            val afd = context.assets.openFd("nsfw_model.tflite")
            FileInputStream(afd.fileDescriptor).use { fis ->
                val mapped = fis.channel.map(
                    FileChannel.MapMode.READ_ONLY,
                    afd.startOffset,
                    afd.declaredLength
                )
                val options = Interpreter.Options().apply {
                    setNumThreads(4)
                    setUseXNNPACK(true)
                }
                val interp = Interpreter(mapped, options)
                val inTensor = interp.getInputTensor(0)
                val shape = inTensor.shape()
                if (shape.size >= 3) inputSize = shape[1]
                inputType = inTensor.dataType()
                val bpp = if (inputType == DataType.UINT8) 1 else 4
                buffer = ByteBuffer.allocateDirect(bpp * inputSize * inputSize * 3)
                    .apply { order(ByteOrder.nativeOrder()) }
                pixels = IntArray(inputSize * inputSize)
                interpreter = interp
            }
            afd.close()
        } catch (_: Exception) {
            interpreter = null
        }
    }

    @Synchronized
    fun analyze(bitmap: Bitmap, sensitivity: Int): NsfwResult {
        val interp = interpreter ?: return NsfwResult(false, false)
        val buf = buffer ?: return NsfwResult(false, false)

        val scaled = if (bitmap.width == inputSize && bitmap.height == inputSize) {
            bitmap
        } else {
            Bitmap.createScaledBitmap(bitmap, inputSize, inputSize, false)
        }
        buf.rewind()
        scaled.getPixels(pixels, 0, inputSize, 0, 0, inputSize, inputSize)
        if (scaled !== bitmap) scaled.recycle()

        val isUint8 = inputType == DataType.UINT8
        for (pixel in pixels) {
            val r = (pixel shr 16) and 0xFF
            val g = (pixel shr 8) and 0xFF
            val b = pixel and 0xFF
            if (isUint8) {
                buf.put(r.toByte())
                buf.put(g.toByte())
                buf.put(b.toByte())
            } else {
                buf.putFloat(r / 255.0f)
                buf.putFloat(g / 255.0f)
                buf.putFloat(b / 255.0f)
            }
        }

        val output = Array(1) { FloatArray(5) }
        interp.run(buf, output)
        val s = output[0]

        val drawings = s[0]
        val hentai = s[1]
        val neutral = s[2]
        val porn = s[3]
        val sexy = s[4]

        val (pornThresh, hentaiThresh, sexyThresh) = when (sensitivity) {
            0 -> Triple(0.55f, 0.55f, 0.72f)
            2 -> Triple(0.28f, 0.28f, 0.40f)
            else -> Triple(0.40f, 0.40f, 0.54f)
        }

        val safeDominant = (neutral + drawings) > 0.72f && porn < 0.22f && hentai < 0.22f
        val explicit = !safeDominant && (porn >= pornThresh || hentai >= hentaiThresh || sexy >= sexyThresh)
        val severe = !safeDominant && (porn >= (pornThresh + 0.14f) || hentai >= (hentaiThresh + 0.14f))
        return NsfwResult(explicit, severe)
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
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.TextView

class OverlayBlurManager(
    private val context: Context,
    private val preferAppOverlay: Boolean
) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private val pool = mutableListOf<View>()
    private var activeCount = 0
    private var blackoutView: View? = null
    private var timerPillView: TextView? = null

    fun showSolidOverlays(rects: List<Rect>, solidBlack: Boolean) {
        val filtered = rects.filter { it.width() >= 48 && it.height() >= 48 }.take(14)
        val overlayType = resolveOverlayType() ?: return
        val pixelFormat = if (solidBlack) PixelFormat.OPAQUE else PixelFormat.TRANSLUCENT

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
                pixelFormat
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

    fun showBlackoutFlash(durationMs: Long = 1400L) {
        val overlayType = resolveOverlayType() ?: return
        removeBlackout()

        val view = FrameLayout(context).apply { setBackgroundColor(Color.BLACK) }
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

    fun updateFloatingTimer(label: String?, warningState: Boolean = false) {
        if (label.isNullOrBlank()) {
            removeFloatingTimer()
            return
        }
        val overlayType = resolveOverlayType() ?: return
        val existing = timerPillView
        if (existing != null) {
            existing.text = label
            styleTimerPill(existing, warningState)
            return
        }

        val tv = TextView(context).apply {
            text = label
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.5f)
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            setPadding(28, 12, 28, 12)
            elevation = 10f
            styleTimerPill(this, warningState)
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.END
            x = 24
            y = 115
        }
        try {
            windowManager.addView(tv, params)
            timerPillView = tv
        } catch (_: Exception) {
        }
    }

    fun removeFloatingTimer() {
        val v = timerPillView ?: return
        try {
            windowManager.removeViewImmediate(v)
        } catch (_: Exception) {
        }
        timerPillView = null
    }

    private fun styleTimerPill(tv: TextView, warningState: Boolean) {
        tv.background = GradientDrawable().apply {
            cornerRadius = 999f
            setColor(if (warningState) Color.argb(235, 185, 28, 28) else Color.argb(225, 15, 23, 42))
            setStroke(2, if (warningState) Color.rgb(252, 165, 165) else Color.rgb(16, 185, 129))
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

    private fun createCoverView(solidBlack: Boolean): View =
        FrameLayout(context).also { applyCoverStyle(it, solidBlack) }

    private fun applyCoverStyle(view: View, solidBlack: Boolean) {
        if (solidBlack) {
            view.setBackgroundColor(Color.BLACK)
        } else {
            view.background = GradientDrawable().apply {
                setColor(Color.argb(254, 7, 11, 20))
                cornerRadius = 16f
                setStroke(2, Color.argb(190, 16, 185, 129))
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
import java.util.concurrent.Callable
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
    private lateinit var femaleDetector: PersonAndFemaleDetector
    private lateinit var nsfwClassifier: NsfwClassifier
    private lateinit var overlayManager: OverlayBlurManager
    private lateinit var powerManager: PowerManager

    private var mediaProjection: MediaProjection? = null
    private var virtualDisplay: VirtualDisplay? = null
    private var imageReader: ImageReader? = null

    private val mainHandler = Handler(Looper.getMainLooper())
    private val loopWorker = Executors.newSingleThreadExecutor()
    private val parallelPool = Executors.newFixedThreadPool(2)
    private val running = AtomicBoolean(false)

    private var captureWidth = 480
    private var captureHeight = 1066
    private var screenWidth = 720
    private var screenHeight = 1600
    private var lastKickTime = 0L

    override fun onCreate() {
        super.onCreate()
        prefs = PrefsManager(this)
        femaleDetector = PersonAndFemaleDetector(this)
        nsfwClassifier = NsfwClassifier(this)
        overlayManager = OverlayBlurManager(this, preferAppOverlay = true)
        powerManager = getSystemService(PowerManager::class.java)

        val dm = resources.displayMetrics
        screenWidth = dm.widthPixels
        screenHeight = dm.heightPixels
        val scale = 480f / screenWidth.coerceAtLeast(1)
        captureWidth = 480
        captureHeight = (screenHeight * scale).toInt().coerceAtLeast(640)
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
        imageReader = ImageReader.newInstance(captureWidth, captureHeight, PixelFormat.RGBA_8888, 3)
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
        loopWorker.execute { scanLoop() }
    }

    private fun scanLoop() {
        while (running.get()) {
            try {
                val fgPkg = BlockerAccessibilityService.currentForegroundPackage
                if (!powerManager.isInteractive ||
                    fgPkg == packageName ||
                    (!prefs.isFemaleBlurEnabled && !prefs.isNsfwBlurEnabled)
                ) {
                    mainHandler.post { overlayManager.clearOverlays() }
                    Thread.sleep(160)
                    continue
                }

                val frame = grabFrame()
                if (frame != null) {
                    val sensitivity = prefs.blurSensitivity
                    val solidBlack = prefs.isSolidBlackCover

                    val femaleFuture = parallelPool.submit(Callable {
                        if (prefs.isFemaleBlurEnabled && femaleDetector.isReady) {
                            femaleDetector.detectFemaleCovers(frame, screenWidth, screenHeight, sensitivity)
                        } else emptyList()
                    })

                    val nsfwFuture = parallelPool.submit(Callable {
                        if (prefs.isNsfwBlurEnabled && nsfwClassifier.isModelLoaded) {
                            nsfwClassifier.analyze(frame, sensitivity)
                        } else NsfwClassifier.NsfwResult(false, false)
                    })

                    val rects = ArrayList(femaleFuture.get())
                    val nsfwRes = nsfwFuture.get()
                    frame.recycle()

                    if (nsfwRes.isExplicit) {
                        rects.add(Rect(0, 0, screenWidth, screenHeight))
                    }

                    if (rects.isNotEmpty()) {
                        prefs.incrementBlurred(rects.size)
                    }

                    mainHandler.post {
                        if (running.get()) {
                            overlayManager.showSolidOverlays(rects, solidBlack)
                        }
                    }

                    if (nsfwRes.isSeverePorn && prefs.isKickOnExplicitEnabled) {
                        val now = System.currentTimeMillis()
                        if (now - lastKickTime > 2500L) {
                            lastKickTime = now
                            prefs.incrementPornKick()
                            BlockerAccessibilityService.instance?.triggerPornKickOut(fgPkg)
                        }
                    }
                }
                Thread.sleep(10)
            } catch (_: InterruptedException) {
                break
            } catch (_: Exception) {
                try {
                    Thread.sleep(60)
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
        loopWorker.shutdownNow()
        parallelPool.shutdownNow()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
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
        private const val VPN_ADDRESS_V4 = "10.10.10.2"
        private const val VPN_DNS_V4 = "10.10.10.1"
        private const val VPN_ADDRESS_V6 = "fd00:b10c::2"
        private const val VPN_DNS_V6 = "fd00:b10c::1"

        @Volatile
        var isRunning: Boolean = false
            private set
    }

    private var vpnInterface: ParcelFileDescriptor? = null
    private val runningFlag = AtomicBoolean(false)
    private val readerExecutor = Executors.newSingleThreadExecutor()
    private val workerPool = Executors.newFixedThreadPool(8)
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
            .setSession("Blocker DNS Shield")
            .addAddress(VPN_ADDRESS_V4, 32)
            .addDnsServer(VPN_DNS_V4)
            .addRoute(VPN_DNS_V4, 32)
            .addAddress(VPN_ADDRESS_V6, 128)
            .addDnsServer(VPN_DNS_V6)
            .addRoute(VPN_DNS_V6, 128)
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
        readerExecutor.execute { runPacketLoop() }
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
                    Thread.sleep(8)
                    continue
                }
                val packetCopy = buffer.copyOf(length)
                workerPool.execute {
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
        if (packet.isEmpty()) return
        val version = (packet[0].toInt() ushr 4) and 0x0F

        if (version == 4) {
            if (packet.size < 28) return
            val ihl = (packet[0].toInt() and 0x0F) * 4
            if (ihl < 20 || packet.size < ihl + 8) return
            if ((packet[9].toInt() and 0xFF) != 17) return

            val srcIp = packet.copyOfRange(12, 16)
            val dstIp = packet.copyOfRange(16, 20)
            val srcPort = ((packet[ihl].toInt() and 0xFF) shl 8) or (packet[ihl + 1].toInt() and 0xFF)
            val dstPort = ((packet[ihl + 2].toInt() and 0xFF) shl 8) or (packet[ihl + 3].toInt() and 0xFF)
            if (dstPort != 53) return

            val dnsOffset = ihl + 8
            if (packet.size <= dnsOffset + 12) return
            val dnsPayload = packet.copyOfRange(dnsOffset, packet.size)
            val responseDns = resolveOrBlockDns(dnsPayload) ?: return

            val respPkt = buildIpv4UdpPacket(dstIp, srcIp, dstPort, srcPort, responseDns)
            writePacket(output, respPkt)
        } else if (version == 6) {
            if (packet.size < 48) return
            if ((packet[6].toInt() and 0xFF) != 17) return

            val srcIp = packet.copyOfRange(8, 24)
            val dstIp = packet.copyOfRange(24, 40)
            val srcPort = ((packet[40].toInt() and 0xFF) shl 8) or (packet[41].toInt() and 0xFF)
            val dstPort = ((packet[42].toInt() and 0xFF) shl 8) or (packet[43].toInt() and 0xFF)
            if (dstPort != 53) return

            val dnsOffset = 48
            if (packet.size <= dnsOffset + 12) return
            val dnsPayload = packet.copyOfRange(dnsOffset, packet.size)
            val responseDns = resolveOrBlockDns(dnsPayload) ?: return

            val respPkt = buildIpv6UdpPacket(dstIp, srcIp, dstPort, srcPort, responseDns)
            writePacket(output, respPkt)
        }
    }

    private fun resolveOrBlockDns(dnsPayload: ByteArray): ByteArray? {
        val domain = extractDnsQueryDomain(dnsPayload)
        return if (domain != null && blocklist.isDomainBlocked(domain)) {
            prefs.incrementBlocked()
            buildNxDomainResponse(dnsPayload)
        } else {
            forwardDnsQuery(dnsPayload)
        }
    }

    private fun writePacket(output: FileOutputStream, pkt: ByteArray) {
        synchronized(output) {
            try {
                output.write(pkt)
            } catch (_: Exception) {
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
            socket.send(DatagramPacket(query, query.size, upstream, 53))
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
        val ipChecksum = computeChecksum16(arr, 0, 20)
        arr[10] = ((ipChecksum ushr 8) and 0xFF).toByte()
        arr[11] = (ipChecksum and 0xFF).toByte()
        return arr
    }

    private fun buildIpv6UdpPacket(
        srcIp: ByteArray,
        dstIp: ByteArray,
        srcPort: Int,
        dstPort: Int,
        payload: ByteArray
    ): ByteArray {
        val udpLen = 8 + payload.size
        val out = ByteBuffer.allocate(40 + udpLen)
        out.putInt(0x60000000)
        out.putShort(udpLen.toShort())
        out.put(17.toByte())
        out.put(64.toByte())
        out.put(srcIp)
        out.put(dstIp)
        out.putShort(srcPort.toShort())
        out.putShort(dstPort.toShort())
        out.putShort(udpLen.toShort())
        out.putShort(0)
        out.put(payload)

        val arr = out.array()
        val sum = computeUdpV6Checksum(srcIp, dstIp, arr, 40, udpLen)
        arr[46] = ((sum ushr 8) and 0xFF).toByte()
        arr[47] = (sum and 0xFF).toByte()
        return arr
    }

    private fun computeChecksum16(buf: ByteArray, offset: Int, len: Int): Int {
        var sum = 0
        var i = offset
        val end = offset + len
        while (i < end) {
            val high = buf[i].toInt() and 0xFF
            val low = if (i + 1 < end) buf[i + 1].toInt() and 0xFF else 0
            sum += (high shl 8) or low
            i += 2
        }
        while ((sum ushr 16) != 0) sum = (sum and 0xFFFF) + (sum ushr 16)
        return sum.inv() and 0xFFFF
    }

    private fun computeUdpV6Checksum(
        srcIp: ByteArray,
        dstIp: ByteArray,
        packet: ByteArray,
        udpOffset: Int,
        udpLen: Int
    ): Int {
        var sum = 0
        for (i in 0 until 16 step 2) {
            sum += ((srcIp[i].toInt() and 0xFF) shl 8) or (srcIp[i + 1].toInt() and 0xFF)
            sum += ((dstIp[i].toInt() and 0xFF) shl 8) or (dstIp[i + 1].toInt() and 0xFF)
        }
        sum += udpLen
        sum += 17
        var i = udpOffset
        val end = udpOffset + udpLen
        while (i < end) {
            val high = packet[i].toInt() and 0xFF
            val low = if (i + 1 < end) packet[i + 1].toInt() and 0xFF else 0
            sum += (high shl 8) or low
            i += 2
        }
        while ((sum ushr 16) != 0) sum = (sum and 0xFFFF) + (sum ushr 16)
        val res = sum.inv() and 0xFFFF
        return if (res == 0) 0xFFFF else res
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
        readerExecutor.shutdownNow()
        workerPool.shutdownNow()
        super.onDestroy()
    }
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

        @Volatile
        var instance: BlockerAccessibilityService? = null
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
            "org.mozilla.firefox",
            "com.opera.browser",
            "com.google.android.googlequicksearchbox",
            "com.google.android.youtube",
            "org.telegram.messenger",
            "com.reddit.frontpage",
            "com.facebook.katana"
        )

        private val SETTINGS_GUARD_PACKAGES = setOf(
            "com.android.settings",
            "com.google.android.packageinstaller",
            "com.android.packageinstaller",
            "com.oplus.appmanager",
            "com.coloros.safecenter",
            "com.oppo.launcher",
            "com.android.launcher"
        )
    }

    private lateinit var prefs: PrefsManager
    private lateinit var blocklist: BlocklistManager
    private lateinit var usageLimitManager: UsageLimitManager
    private lateinit var overlayManager: OverlayBlurManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private var lastSearchBlockTime = 0L

    private val limitTicker = object : Runnable {
        override fun run() {
            if (!isServiceRunning) return
            checkActiveUsageLimitAndBadge()
            mainHandler.postDelayed(this, 1000L)
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        isServiceRunning = true
        instance = this
        prefs = PrefsManager(this)
        blocklist = BlocklistManager(this)
        usageLimitManager = UsageLimitManager(this)
        overlayManager = OverlayBlurManager(this, preferAppOverlay = false)
        mainHandler.postDelayed(limitTicker, 1000L)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val pkg = event.packageName?.toString() ?: return
        if (pkg != "com.android.systemui") {
            currentForegroundPackage = pkg
        }

        // 1) Anti-Uninstall & Anti-Tamper Guard (including OPPO ColorOS dialogs)
        if (prefs.isAntiTamperEnabled && prefs.hasPin() && !prefs.isAdminUnlocked()) {
            if (SETTINGS_GUARD_PACKAGES.contains(pkg)) {
                if (isSensitiveBlockerSettingsScreen(rootInActiveWindow)) {
                    performGlobalAction(GLOBAL_ACTION_HOME)
                    launchLockScreen(LockOverlayActivity.MODE_ADMIN_PIN, null)
                    return
                }
            }
        }

        // 2) Locked App Blocker (with Per-App Passwords)
        if (pkg != packageName && prefs.lockedAppPackages.contains(pkg) && !prefs.isAppTemporarilyUnlocked(pkg)) {
            performGlobalAction(GLOBAL_ACTION_HOME)
            launchLockScreen(LockOverlayActivity.MODE_APP_LOCK, pkg)
            return
        }

        // 3) Explicit Search / URL / Incognito Keyword Guard
        if (prefs.isSearchGuardEnabled && SEARCH_GUARD_PACKAGES.contains(pkg)) {
            val now = System.currentTimeMillis()
            if (now - lastSearchBlockTime < 1400L) return

            val eventText = event.text?.joinToString(" ") ?: ""
            if (blocklist.containsExplicitKeyword(eventText) ||
                hasExplicitTextInTree(rootInActiveWindow, 0)
            ) {
                lastSearchBlockTime = now
                prefs.incrementBlockedSearch()
                mainHandler.post {
                    overlayManager.showBlackoutFlash(1500L)
                    Toast.makeText(this, R.string.search_blocked_toast, Toast.LENGTH_SHORT).show()
                }
                if (prefs.isKickOnExplicitEnabled) {
                    performGlobalAction(GLOBAL_ACTION_HOME)
                } else {
                    performGlobalAction(GLOBAL_ACTION_BACK)
                }
            }
        }
    }

    fun triggerPornKickOut(offendingPkg: String) {
        mainHandler.post {
            overlayManager.showBlackoutFlash(1800L)
            Toast.makeText(this, R.string.porn_kicked_toast, Toast.LENGTH_LONG).show()
            performGlobalAction(GLOBAL_ACTION_HOME)
            launchLockScreen(LockOverlayActivity.MODE_PORN_KICK, offendingPkg)
        }
    }

    private fun checkActiveUsageLimitAndBadge() {
        val pkg = currentForegroundPackage
        if (pkg.isBlank() || pkg == packageName) {
            overlayManager.removeFloatingTimer()
            return
        }

        val status = usageLimitManager.evaluateAppStatus(pkg)
        if (status == null) {
            overlayManager.removeFloatingTimer()
            return
        }

        if (status.exceeded && !prefs.isAppTemporarilyUnlocked(pkg)) {
            overlayManager.removeFloatingTimer()
            performGlobalAction(GLOBAL_ACTION_HOME)
            launchLockScreen(LockOverlayActivity.MODE_LIMIT_REACHED, pkg)
            return
        }

        if (prefs.isFloatingTimerEnabled) {
            val rem = status.remainingSeconds
            val mins = rem / 60
            val secs = rem % 60
            val label = String.format("⏱ %02d:%02d", mins, secs)
            overlayManager.updateFloatingTimer(label, warningState = rem <= 120L)
        } else {
            overlayManager.removeFloatingTimer()
        }
    }

    private fun hasExplicitTextInTree(node: AccessibilityNodeInfo?, depth: Int): Boolean {
        if (node == null || depth > 8) return false
        val cls = node.className?.toString() ?: ""
        val t = node.text?.toString() ?: ""
        val desc = node.contentDescription?.toString() ?: ""
        val viewId = node.viewIdResourceName ?: ""

        val isUrlOrSearch = cls.contains("EditText", ignoreCase = true) ||
            viewId.contains("url_bar", ignoreCase = true) ||
            viewId.contains("search", ignoreCase = true) ||
            t.length in 2..140

        if (isUrlOrSearch && (blocklist.containsExplicitKeyword(t) || blocklist.containsExplicitKeyword(desc))) {
            return true
        }
        if (viewId.contains("url_bar", ignoreCase = true) && t.contains(".")) {
            val host = t.substringAfter("://").substringBefore("/").substringBefore("?")
            if (blocklist.isDomainBlocked(host)) return true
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

        val mentionsApp = joined.contains("blocker") || joined.contains("الدرع")
        val mentionsDangerAction =
            joined.contains("uninstall") || joined.contains("إلغاء التثبيت") ||
            joined.contains("الغاء التثبيت") || joined.contains("حذف") || joined.contains("إزالة") ||
            joined.contains("deactivate") || joined.contains("إلغاء التنشيط") ||
            joined.contains("إلغاء التفعيل") || joined.contains("force stop") ||
            joined.contains("إيقاف إجباري") || joined.contains("ايقاف اجباري") ||
            joined.contains("device admin") || joined.contains("مسؤول الجهاز") ||
            joined.contains("accessibility") || joined.contains("إمكانية الوصول") ||
            joined.contains("app info") || joined.contains("معلومات التطبيق")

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

    private fun launchLockScreen(mode: String, pkg: String?) {
        val intent = Intent(this, LockOverlayActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            putExtra(LockOverlayActivity.EXTRA_MODE, mode)
            if (pkg != null) putExtra(LockOverlayActivity.EXTRA_PKG, pkg)
        }
        startActivity(intent)
    }

    override fun onInterrupt() {
        mainHandler.post {
            overlayManager.clearOverlays()
            overlayManager.removeFloatingTimer()
        }
    }

    override fun onDestroy() {
        isServiceRunning = false
        instance = null
        mainHandler.removeCallbacksAndMessages(null)
        mainHandler.post {
            overlayManager.clearOverlays()
            overlayManager.removeFloatingTimer()
        }
        super.onDestroy()
    }
}
EOF

cat << 'EOF' > app/src/main/java/com/blocker/app/BlockerAdminReceiver.kt
package com.blocker.app

import android.app.admin.DeviceAdminReceiver
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent

class BlockerAdminReceiver : DeviceAdminReceiver() {

    override fun onEnabled(context: Context, intent: Intent) {
        super.onEnabled(context, intent)
        applyDeviceOwnerProtections(context)
    }

    override fun onDisableRequested(context: Context, intent: Intent): CharSequence {
        return context.getString(R.string.admin_disable_warning)
    }

    companion object {
        fun applyDeviceOwnerProtections(context: Context) {
            try {
                val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
                val admin = ComponentName(context, BlockerAdminReceiver::class.java)
                if (dpm.isDeviceOwnerApp(context.packageName)) {
                    dpm.setUninstallBlocked(admin, context.packageName, true)
                }
            } catch (_: Exception) {
            }
        }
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
        val action = intent?.action ?: return
        if (action != Intent.ACTION_BOOT_COMPLETED &&
            action != Intent.ACTION_LOCKED_BOOT_COMPLETED &&
            action != "android.intent.action.QUICKBOOT_POWERON" &&
            action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) return

        val prefs = PrefsManager(context)
        BlockerAdminReceiver.applyDeviceOwnerProtections(context)

        if (prefs.isVpnProtectionEnabled && VpnService.prepare(context) == null) {
            val vpnIntent = Intent(context, BlockerVpnService::class.java).apply {
                this.action = BlockerVpnService.ACTION_START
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
