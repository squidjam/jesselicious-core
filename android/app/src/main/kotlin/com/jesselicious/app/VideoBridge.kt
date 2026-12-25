package com.jesselicious.app

import android.app.Activity
import android.content.ContentValues
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

object VideoBridge {
    const val CHANNEL = "gymmane/video"

    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var writer: Mp4Writer? = null

    fun attach(activity: Activity, channel: MethodChannel) {
        channel.setMethodCallHandler { call, result ->
            fun reply(block: () -> Any?) = worker.execute {
                val output = runCatching(block)
                main.post {
                    output.fold({ result.success(it) }, { result.error("video", it.message, null) })
                }
            }
            when (call.method) {
                "start" -> {
                    val path = call.argument<String>("path") ?: return@setMethodCallHandler result.error("video", "path", null)
                    val width = call.argument<Int>("width") ?: 1080
                    val height = call.argument<Int>("height") ?: 1920
                    val fps = call.argument<Int>("fps") ?: 30
                    if (width < 2 || height < 2 || width % 2 != 0 || height % 2 != 0 || fps < 1) {
                        return@setMethodCallHandler result.error("video", "invalid dimensions or frame rate", null)
                    }
                    reply {
                        writer?.cancel()
                        writer = Mp4Writer(path, width, height, fps)
                        true
                    }
                }
                "frame" -> {
                    val rgba = call.argument<ByteArray>("rgba") ?: return@setMethodCallHandler result.error("video", "rgba", null)
                    val stride = call.argument<Int>("stride") ?: 0
                    reply {
                        (writer ?: error("not started")).frame(rgba, stride)
                        true
                    }
                }
                "finish" -> reply {
                    val current = writer ?: error("not started")
                    writer = null
                    try {
                        current.finish()
                    } catch (error: Exception) {
                        current.cancel()
                        throw error
                    }
                }
                "cancel" -> reply {
                    writer?.cancel()
                    writer = null
                    true
                }
                "save" -> {
                    val path = call.argument<String>("path") ?: return@setMethodCallHandler result.error("video", "path", null)
                    val name = call.argument<String>("name") ?: "jesselicious.mp4"
                    reply { save(activity, File(path), name) }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun save(activity: Activity, file: File, name: String): Boolean {
        if (!file.isFile || file.length() == 0L) return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Video.Media.DISPLAY_NAME, name)
                put(MediaStore.Video.Media.MIME_TYPE, "video/mp4")
                put(MediaStore.Video.Media.RELATIVE_PATH, "${Environment.DIRECTORY_MOVIES}/Jesselicious")
                put(MediaStore.Video.Media.IS_PENDING, 1)
            }
            val resolver = activity.contentResolver
            val uri = resolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, values) ?: return false
            try {
                resolver.openOutputStream(uri)?.use { output -> file.inputStream().use { it.copyTo(output) } }
                    ?: error("could not open media output")
                values.clear()
                values.put(MediaStore.Video.Media.IS_PENDING, 0)
                if (resolver.update(uri, values, null, null) <= 0) error("could not publish video")
                return true
            } catch (error: Exception) {
                resolver.delete(uri, null, null)
                throw error
            }
        }
        val directory = File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES), "Jesselicious")
        if (!directory.exists() && !directory.mkdirs()) return false
        val target = File(directory, name)
        try {
            file.copyTo(target, overwrite = true)
            MediaScannerConnection.scanFile(activity, arrayOf(target.absolutePath), arrayOf("video/mp4"), null)
            return true
        } catch (error: Exception) {
            target.delete()
            throw error
        }
    }
}

private class Mp4Writer(private val path: String, private val width: Int, private val height: Int, private val fps: Int) {
    private val codec: MediaCodec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
    private val muxer = MediaMuxer(path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    private val info = MediaCodec.BufferInfo()
    private var track = -1
    private var started = false
    private var count = 0L
    private var released = false

    init {
        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible)
            setInteger(MediaFormat.KEY_BIT_RATE, 10_000_000)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
        }
        codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        codec.start()
    }

    fun frame(rgba: ByteArray, stride: Int) {
        val sourceWidth = if (stride > 0) stride else width
        require(sourceWidth >= width && rgba.size >= sourceWidth * height * 4) { "frame size" }
        val index = nextInput()
        val image = codec.getInputImage(index) ?: error("no input image")
        val y = image.planes[0]
        val u = image.planes[1]
        val v = image.planes[2]
        val yBuffer = y.buffer
        val uBuffer = u.buffer
        val vBuffer = v.buffer
        val yRow = y.rowStride
        val yPixel = y.pixelStride
        val uRow = u.rowStride
        val uPixel = u.pixelStride
        val vRow = v.rowStride
        val vPixel = v.pixelStride
        for (row in 0 until height) {
            var source = row * sourceWidth * 4
            var destination = row * yRow
            val chromaRow = row % 2 == 0
            val chromaIndex = row / 2
            for (column in 0 until width) {
                val red = rgba[source].toInt() and 0xFF
                val green = rgba[source + 1].toInt() and 0xFF
                val blue = rgba[source + 2].toInt() and 0xFF
                yBuffer.put(destination, (((66 * red + 129 * green + 25 * blue + 128) shr 8) + 16).toByte())
                if (chromaRow && column % 2 == 0) {
                    val chromaColumn = column / 2
                    uBuffer.put(chromaIndex * uRow + chromaColumn * uPixel, (((-38 * red - 74 * green + 112 * blue + 128) shr 8) + 128).toByte())
                    vBuffer.put(chromaIndex * vRow + chromaColumn * vPixel, (((112 * red - 94 * green - 18 * blue + 128) shr 8) + 128).toByte())
                }
                source += 4
                destination += yPixel
            }
        }
        codec.queueInputBuffer(index, 0, width * height * 3 / 2, count * 1_000_000L / fps, 0)
        count++
        drain(false)
    }

    fun finish(): String {
        try {
            val index = nextInput()
            codec.queueInputBuffer(index, 0, 0, count * 1_000_000L / fps, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
            drain(true)
            release()
            return path
        } catch (error: Exception) {
            cancel()
            throw error
        }
    }

    fun cancel() {
        runCatching { release() }
        File(path).delete()
    }

    private fun nextInput(): Int {
        while (true) {
            val index = codec.dequeueInputBuffer(10_000)
            if (index >= 0) return index
            drain(false)
        }
    }

    private fun drain(end: Boolean) {
        while (true) {
            val index = codec.dequeueOutputBuffer(info, if (end) 10_000 else 0)
            when {
                index == MediaCodec.INFO_TRY_AGAIN_LATER -> if (!end) return
                index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    track = muxer.addTrack(codec.outputFormat)
                    muxer.start()
                    started = true
                }
                index >= 0 -> {
                    val buffer = codec.getOutputBuffer(index)
                    if (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0) info.size = 0
                    if (buffer != null && info.size > 0 && started) {
                        buffer.position(info.offset)
                        buffer.limit(info.offset + info.size)
                        muxer.writeSampleData(track, buffer, info)
                    }
                    codec.releaseOutputBuffer(index, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
                }
            }
        }
    }

    private fun release() {
        if (released) return
        released = true
        try {
            runCatching { codec.stop() }
        } finally {
            codec.release()
        }
        try {
            if (started) runCatching { muxer.stop() }
        } finally {
            muxer.release()
        }
    }
}