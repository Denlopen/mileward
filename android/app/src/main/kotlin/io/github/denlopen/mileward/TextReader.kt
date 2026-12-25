package io.github.denlopen.mileward

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import com.googlecode.leptonica.android.AdaptiveMap
import com.googlecode.leptonica.android.Convert
import com.googlecode.leptonica.android.Pix
import com.googlecode.leptonica.android.ReadFile
import com.googlecode.leptonica.android.Rotate
import com.googlecode.leptonica.android.Skew
import com.googlecode.tesseract.android.TessBaseAPI
import java.io.File
import java.io.IOException
import kotlin.math.abs
import kotlin.math.max

/** Reads the text in a photo with Tesseract, on the phone. Slow: not for the main thread. */
class TextReader(private val context: Context) {

    /**
     * [evenShadows] picks black from white by each letter's surroundings instead of once for the
     * whole photo. Each way loses different receipts, so the app tries both.
     */
    fun read(path: String, evenShadows: Boolean): List<Map<String, Any>> {
        val page = straighten(load(path))
        val tesseract = TessBaseAPI()
        try {
            if (!tesseract.init(modelFolder().path, "eng", TessBaseAPI.OEM_LSTM_ONLY)) {
                throw IOException("Tesseract did not start")
            }
            // One column of lines of any size: keeps a label and its amount on one row.
            tesseract.pageSegMode = TessBaseAPI.PageSegMode.PSM_SINGLE_COLUMN
            tesseract.setVariable("thresholding_method", if (evenShadows) "2" else "0")
            // Read a table's lines like any others.
            tesseract.setVariable("textord_tabfind_find_tables", "0")
            tesseract.setVariable("user_defined_dpi", "300")
            tesseract.setVariable("preserve_interword_spaces", "1")
            tesseract.setImage(page)
            tesseract.utF8Text // runs the recognition
            return lines(tesseract)
        } finally {
            tesseract.recycle()
            page.recycle()
        }
    }

    /** Each line with its place on the page, so the app can rebuild the printed rows. */
    private fun lines(tesseract: TessBaseAPI): List<Map<String, Any>> {
        val found = mutableListOf<Map<String, Any>>()
        val level = TessBaseAPI.PageIteratorLevel.RIL_TEXTLINE
        val each = tesseract.resultIterator ?: return found
        try {
            each.begin()
            do {
                val text = each.getUTF8Text(level)?.trim().orEmpty()
                if (text.isEmpty()) continue
                val box = each.getBoundingRect(level)
                found += mapOf(
                    "text" to text,
                    "left" to box.left.toDouble(),
                    "top" to box.top.toDouble(),
                    "bottom" to box.bottom.toDouble(),
                )
            } while (each.next(level))
        } finally {
            each.delete()
        }
        return found
    }

    /** The photo the right way up, its long side at most [LONG_SIDE]. */
    private fun load(path: String): Bitmap {
        val size = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, size)
        val long = max(size.outWidth, size.outHeight)
        val options = BitmapFactory.Options()
        while (long / (options.inSampleSize.coerceAtLeast(1) * 2) >= LONG_SIDE) {
            options.inSampleSize = options.inSampleSize.coerceAtLeast(1) * 2
        }
        val photo = BitmapFactory.decodeFile(path, options) ?: throw IOException("Not a photo")

        val turn = Matrix()
        val scale = LONG_SIDE.toFloat() / max(photo.width, photo.height)
        if (scale < 1) turn.postScale(scale, scale)
        when (ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, 0)) {
            ExifInterface.ORIENTATION_ROTATE_90 -> turn.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> turn.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> turn.postRotate(270f)
        }
        return Bitmap.createBitmap(photo, 0, 0, photo.width, photo.height, turn, true)
    }

    /** Evens out the light, then levels the lines. Tesseract needs both. */
    private fun straighten(photo: Bitmap): Pix {
        val colour = ReadFile.readBitmap(photo)
        val grey = Convert.convertTo8(colour)
        colour.recycle()
        val even = AdaptiveMap.backgroundNormMorph(grey, 4, 9, 200)
        grey.recycle()
        val tilt = FloatArray(2) // degrees, confidence
        val level = Skew.deskew(even, 4, 12f, 1f, 2, 130, tilt)
        // Leptonica measures the tilt of a sparse receipt well, but below a confidence of 3 leaves
        // it tilted. Turn it here, unless it's so slight that turning would only blur small print.
        if (tilt[1] >= 3f || tilt[1] < 1.5f || abs(tilt[0]) < 2f) {
            even.recycle()
            return level
        }
        level.recycle()
        val turned = Rotate.rotate(even, tilt[0], true, false)
        even.recycle()
        return turned
    }

    /** Tesseract reads its model from a file, so unpack it once. */
    private fun modelFolder(): File {
        val folder = context.noBackupFilesDir
        val model = File(folder, "tessdata/eng.traineddata")
        if (!model.exists()) {
            model.parentFile!!.mkdirs()
            val part = File(model.path + ".part")
            context.assets.open("tessdata/eng.traineddata").use { from ->
                part.outputStream().use { from.copyTo(it) }
            }
            if (!part.renameTo(model)) throw IOException("Could not unpack the text model")
        }
        return folder
    }

    private companion object {
        const val LONG_SIDE = 2000
    }
}
