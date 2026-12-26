package io.github.denlopen.mileward

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import java.io.IOException
import kotlin.math.max

/** The photo at [path] the right way up, its long side at most [longSide]. */
fun uprightPhoto(path: String, longSide: Int): Bitmap {
    val size = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeFile(path, size)
    val long = max(size.outWidth, size.outHeight)
    val options = BitmapFactory.Options()
    while (long / (options.inSampleSize.coerceAtLeast(1) * 2) >= longSide) {
        options.inSampleSize = options.inSampleSize.coerceAtLeast(1) * 2
    }
    val photo = BitmapFactory.decodeFile(path, options) ?: throw IOException("Not a photo")

    val turn = Matrix()
    val scale = longSide.toFloat() / max(photo.width, photo.height)
    if (scale < 1) turn.postScale(scale, scale)
    when (ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, 0)) {
        ExifInterface.ORIENTATION_ROTATE_90 -> turn.postRotate(90f)
        ExifInterface.ORIENTATION_ROTATE_180 -> turn.postRotate(180f)
        ExifInterface.ORIENTATION_ROTATE_270 -> turn.postRotate(270f)
    }
    return Bitmap.createBitmap(photo, 0, 0, photo.width, photo.height, turn, true)
}
