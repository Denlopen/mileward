package io.github.denlopen.mileward

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.PointF
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.FloatBuffer
import kotlin.math.ceil
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Reads the text on a dashboard or a receipt with PaddleOCR, on the phone. Slow: not for the main
 * thread.
 */
class DashboardReader(private val context: Context) {
    private val runtime = OrtEnvironment.getEnvironment()
    private val smooth = Paint(Paint.FILTER_BITMAP_FLAG)

    /**
     * Each piece of text with how sure the model is and its place, as fractions of the photo. Also its
     * corners in pixels, clockwise from the top left, which show how far the photo is tilted. The
     * letters are read from the photo at [longSide]; a receipt's small print needs more than a dashboard.
     */
    fun read(path: String, longSide: Int = LONG_SIDE): List<Map<String, Any>> {
        val photo = uprightPhoto(path, longSide)
        val boxes = open("det.onnx").use { find(it, photo) }
        if (boxes.isEmpty()) return emptyList()
        return open("rec.onnx").use { model ->
            val letters = letters(model)
            boxes.mapNotNull { box ->
                val (text, sure) = text(model, letters, photo, box)
                if (text.isBlank() || sure < SURE) return@mapNotNull null
                mapOf(
                    "text" to text,
                    "sure" to sure.toDouble(),
                    "corners" to box.flatMap { listOf(it.x.toDouble(), it.y.toDouble()) },
                    "left" to fraction(box.minOf { it.x }, photo.width),
                    "top" to fraction(box.minOf { it.y }, photo.height),
                    "right" to fraction(box.maxOf { it.x }, photo.width),
                    "bottom" to fraction(box.maxOf { it.y }, photo.height),
                )
            }
        }
    }

    private fun fraction(at: Float, of: Int) = (at / of).coerceIn(0f, 1f).toDouble()

    private fun open(model: String): OrtSession {
        val bytes = context.assets.open("paddleocr/$model").use { it.readBytes() }
        return OrtSession.SessionOptions().use { options ->
            // More threads would spill onto a phone's slow cores and hold up the fast ones.
            options.setIntraOpNumThreads(min(4, Runtime.getRuntime().availableProcessors()))
            runtime.createSession(bytes, options)
        }
    }

    /** Where the text is, as the corners of each box in [photo]. */
    private fun find(model: OrtSession, photo: Bitmap): List<List<PointF>> {
        val scale = max(
            LONG_SIDE.toFloat() / max(photo.width, photo.height),
            SHORT_SIDE.toFloat() / min(photo.width, photo.height),
        )
        // The model needs sides that divide by 32.
        val width = max(1, (photo.width * scale / 32).roundToInt()) * 32
        val height = max(1, (photo.height * scale / 32).roundToInt()) * 32
        val page = Bitmap.createScaledBitmap(photo, width, height, true)
        val map = run(model, page, width) { output -> FloatArray(output.remaining()).also(output::get) }
        return TextBoxes(map, width, height).find().map { box ->
            box.map {
                PointF(
                    (it.x * photo.width / width).coerceIn(0f, photo.width - 1f),
                    (it.y * photo.height / height).coerceIn(0f, photo.height - 1f),
                )
            }
        }
    }

    /** The text in [box] and the model's average confidence in its letters. */
    private fun text(model: OrtSession, letters: List<String>, photo: Bitmap, box: List<PointF>): Pair<String, Float> {
        val line = levelled(photo, box)
        return run(model, line, max(LINE_WIDTH, line.width)) { output ->
            val text = StringBuilder()
            var sure = 0f
            var count = 0
            var last = 0
            while (output.remaining() >= letters.size) {
                var best = 0
                var likely = 0f
                for (i in letters.indices) {
                    val value = output.get()
                    if (value > likely) {
                        likely = value
                        best = i
                    }
                }
                // A letter spans several steps; a blank step parts two of the same letter.
                if (best != 0 && best != last) {
                    text.append(letters[best])
                    sure += likely
                    count++
                }
                last = best
            }
            text.toString() to if (count == 0) 0f else sure / count
        }
    }

    /** What each of the model's outputs stands for: nothing, its own list, then a space. */
    private fun letters(model: OrtSession): List<String> {
        val own = model.metadata.customMetadata.getValue("character").removeSuffix("\n").split("\n")
        return listOf("") + own.map { it.removeSuffix("\r") } + " "
    }

    /** [box] cut out of [photo], turned level and [LINE_HEIGHT] high. */
    private fun levelled(photo: Bitmap, box: List<PointF>): Bitmap {
        fun side(a: Int, b: Int) = hypot(box[a].x - box[b].x, box[a].y - box[b].y)
        var width = max(side(0, 1), side(2, 3))
        var height = max(side(0, 3), side(1, 2))
        var corners = box
        if (height >= width * 1.5f) { // text running up the side
            corners = box.drop(1) + box.take(1)
            width = height.also { height = width }
        }
        val long = ceil(LINE_HEIGHT * width / height.coerceAtLeast(1f)).coerceIn(1f, MAX_LINE_WIDTH)
        val high = LINE_HEIGHT.toFloat()
        val turn = Matrix()
        turn.setPolyToPoly(
            corners.flatMap { listOf(it.x, it.y) }.toFloatArray(), 0,
            floatArrayOf(0f, 0f, long, 0f, long, high, 0f, high), 0, 4,
        )
        val line = Bitmap.createBitmap(long.toInt(), LINE_HEIGHT, Bitmap.Config.ARGB_8888)
        Canvas(line).drawBitmap(photo, turn, smooth)
        return line
    }

    /** Runs [model] on [image], padded on the right to [width] with mid grey. */
    private fun <T> run(model: OrtSession, image: Bitmap, width: Int, use: (FloatBuffer) -> T): T {
        val height = image.height
        val pixels = IntArray(image.width * height)
        image.getPixels(pixels, 0, image.width, 0, 0, image.width, height)
        val area = width * height
        val input = ByteBuffer.allocateDirect(3 * area * 4).order(ByteOrder.nativeOrder()).asFloatBuffer()
        for (y in 0 until height) for (x in 0 until image.width) {
            val colour = pixels[y * image.width + x]
            // Blue, green, red: the order the models were trained on. Each from -1 to 1.
            for (channel in 0..2) {
                input.put(channel * area + y * width + x, (colour shr (8 * channel) and 0xff) / 127.5f - 1f)
            }
        }
        val shape = longArrayOf(1, 3, height.toLong(), width.toLong())
        return OnnxTensor.createTensor(runtime, input, shape).use { tensor ->
            model.run(mapOf(model.inputNames.first() to tensor)).use { use((it[0] as OnnxTensor).floatBuffer) }
        }
    }

    companion object {
        const val RECEIPT_SIDE = 2000
        private const val LONG_SIDE = 1280
        private const val SHORT_SIDE = 736
        private const val LINE_HEIGHT = 48
        private const val LINE_WIDTH = 320
        private const val MAX_LINE_WIDTH = 3200f
        private const val SURE = .5f
    }
}
