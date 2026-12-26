package io.github.denlopen.mileward

import android.graphics.PointF
import kotlin.math.abs
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

/**
 * Turns PaddleOCR's map of how likely each pixel is text into tilted boxes around the text.
 * Follows PaddleOCR's own steps and limits (DBPostProcess).
 */
class TextBoxes(private val map: FloatArray, private val width: Int, private val height: Int) {

    /** Corners of each box, in map pixels: top left, top right, bottom right, bottom left. */
    fun find(): List<List<PointF>> {
        val text = thickened()
        val found = mutableListOf<List<PointF>>()
        val waiting = IntArray(width * height)
        for (start in text.indices) {
            if (!text[start]) continue
            box(patch(text, start, waiting))?.let { found += it }
        }
        return found
    }

    /** Text pixels, grown by one right and down so broken strokes join up. */
    private fun thickened(): BooleanArray {
        val text = BooleanArray(map.size)
        for (y in 0 until height) for (x in 0 until width) {
            if (map[y * width + x] <= TEXT) continue
            for (down in 0..min(1, height - 1 - y)) for (right in 0..min(1, width - 1 - x)) {
                text[(y + down) * width + x + right] = true
            }
        }
        return text
    }

    /** Clears the patch of touching pixels at [start] and returns the ends of each of its rows. */
    private fun patch(text: BooleanArray, start: Int, waiting: IntArray): List<PointF> {
        val left = HashMap<Int, Int>()
        val right = HashMap<Int, Int>()
        var count = 0
        waiting[count++] = start
        text[start] = false
        while (count > 0) {
            val at = waiting[--count]
            val x = at % width
            val y = at / width
            left[y] = min(left[y] ?: x, x)
            right[y] = max(right[y] ?: x, x)
            for (ny in max(0, y - 1)..min(height - 1, y + 1)) {
                for (nx in max(0, x - 1)..min(width - 1, x + 1)) {
                    val next = ny * width + nx
                    if (!text[next]) continue
                    text[next] = false
                    waiting[count++] = next
                }
            }
        }
        return left.map { (y, x) -> PointF(x.toFloat(), y.toFloat()) } +
            right.map { (y, x) -> PointF(x.toFloat(), y.toFloat()) }
    }

    private fun box(ends: List<PointF>): List<PointF>? {
        val tight = smallestRect(outline(ends)) ?: return null
        if (min(tight.along, tight.across) < 3 || likelihood(tight) < BOX) return null
        // The model marks only the middle of the letters; grow the box to take in all of them.
        val grow = tight.along * tight.across * GROWTH / (2 * (tight.along + tight.across))
        return clockwise(tight.grown(grow).corners())
    }

    /** A rectangle about ([x], [y]), its [along] side in the direction ([ux], [uy]). */
    private class Rect(
        val x: Float, val y: Float, val ux: Float, val uy: Float, val along: Float, val across: Float,
    ) {
        fun grown(by: Float) = Rect(x, y, ux, uy, along + 2 * by, across + 2 * by)

        fun corners() = listOf(-1 to -1, 1 to -1, 1 to 1, -1 to 1).map { (a, b) ->
            val p = a * along / 2
            val q = b * across / 2
            PointF(x + p * ux - q * uy, y + p * uy + q * ux)
        }

        fun holds(px: Int, py: Int): Boolean {
            val dx = px - x
            val dy = py - y
            return abs(dx * ux + dy * uy) <= along / 2 + .5f && abs(dy * ux - dx * uy) <= across / 2 + .5f
        }
    }

    /** Average likelihood of text inside [rect]. */
    private fun likelihood(rect: Rect): Float {
        val corners = rect.corners()
        var sum = 0.0
        var count = 0
        val rows = corners.minOf { it.y }.toInt().coerceAtLeast(0)..corners.maxOf { it.y }.toInt().coerceAtMost(height - 1)
        val columns = corners.minOf { it.x }.toInt().coerceAtLeast(0)..corners.maxOf { it.x }.toInt().coerceAtMost(width - 1)
        for (y in rows) for (x in columns) {
            if (!rect.holds(x, y)) continue
            sum += map[y * width + x]
            count++
        }
        return if (count == 0) 0f else (sum / count).toFloat()
    }

    /** The convex outline of [points]. */
    private fun outline(points: List<PointF>): List<PointF> {
        val sorted = points.distinctBy { it.x to it.y }.sortedWith(compareBy({ it.x }, { it.y }))
        if (sorted.size < 3) return sorted
        fun half(from: List<PointF>): List<PointF> {
            val side = ArrayList<PointF>()
            for (p in from) {
                while (side.size > 1) {
                    val a = side[side.size - 2]
                    val b = side.last()
                    if ((b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x) > 0) break
                    side.removeAt(side.size - 1)
                }
                side += p
            }
            return side.dropLast(1)
        }
        return half(sorted) + half(sorted.reversed())
    }

    /** The smallest rectangle around [outline]; one of its sides lies along the outline. */
    private fun smallestRect(outline: List<PointF>): Rect? {
        if (outline.size < 3) return null
        var best: Rect? = null
        for (i in outline.indices) {
            val a = outline[i]
            val b = outline[(i + 1) % outline.size]
            val length = hypot(b.x - a.x, b.y - a.y)
            val ux = (b.x - a.x) / length
            val uy = (b.y - a.y) / length
            val along = outline.map { it.x * ux + it.y * uy }
            val across = outline.map { it.y * ux - it.x * uy }
            val p = (along.min() + along.max()) / 2
            val q = (across.min() + across.max()) / 2
            val rect = Rect(
                p * ux - q * uy, p * uy + q * ux, ux, uy,
                along.max() - along.min(), across.max() - across.min(),
            )
            if (best == null || rect.along * rect.across < best.along * best.across) best = rect
        }
        return best
    }

    private fun clockwise(corners: List<PointF>): List<PointF> {
        val byX = corners.sortedBy { it.x }
        val (topLeft, bottomLeft) = byX.take(2).sortedBy { it.y }
        val (topRight, bottomRight) = byX.drop(2).sortedBy { it.y }
        return listOf(topLeft, topRight, bottomRight, bottomLeft)
    }

    private companion object {
        const val TEXT = .3f
        const val BOX = .5f
        const val GROWTH = 1.6f
    }
}
