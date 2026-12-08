package com.jesselicious.app

import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

object VoiceBridge {
    const val CHANNEL = "jesselicious/voice"
    private var tts: TextToSpeech? = null
    private var ready = false
    private var starting = false
    private val waiting = mutableListOf<() -> Unit>()
    private var listening: MethodChannel.Result? = null
    private var testId = ""
    private var tests = 0
    private var utterances = 0
    private var activeId = ""
    private var audioFocus = false
    private var audioManager: AudioManager? = null
    private var audioFocusRequest: AudioFocusRequest? = null
    private val main = Handler(Looper.getMainLooper())
    private val focusListener = AudioManager.OnAudioFocusChangeListener { change ->
        if (change == AudioManager.AUDIOFOCUS_LOSS) {
            audioFocus = false
        }
    }

    fun attach(context: Context, channel: MethodChannel) {
        val app = context.applicationContext
        audioManager = app.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "say" -> {
                    val text = call.argument<String>("text") ?: ""
                    val lang = call.argument<String>("lang") ?: ""
                    val volume = call.argument<Double>("volume")?.toFloat() ?: 1f
                    val duck = call.argument<Boolean>("duck") ?: true
                    if (text.isNotEmpty()) ensure(app) { if (ready) speak(text, lang, volume, duck) }
                    finish()
                    result.success(true)
                }
                "sayWait" -> {
                    val text = call.argument<String>("text") ?: ""
                    val lang = call.argument<String>("lang") ?: ""
                    val volume = call.argument<Double>("volume")?.toFloat() ?: 1f
                    val duck = call.argument<Boolean>("duck") ?: true
                    finish()
                    if (text.isEmpty()) {
                        result.success(false)
                    } else {
                        listening = result
                        tests++
                        val id = nextId(prefix = "test")
                        testId = id
                        ensure(app) { if (ready) speak(text, lang, volume, duck, id) else finish() }
                    }
                }
                "stop" -> {
                    finish()
                    try {
                        tts?.stop()
                    } catch (_: Exception) {
                    }
                    activeId = ""
                    abandonFocus()
                    result.success(true)
                }
                "check" -> {
                    val lang = call.argument<String>("lang") ?: ""
                    ensure(app) { result.success(status(lang)) }
                }
                "settings" -> {
                    result.success(
                        try {
                            app.startActivity(Intent("com.android.settings.TTS_SETTINGS").addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                            true
                        } catch (_: Exception) {
                            false
                        }
                    )
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun ensure(context: Context, then: () -> Unit) {
        if (ready && tts != null) {
            then()
            return
        }
        waiting.add(then)
        if (starting) return
        starting = true
        tts = TextToSpeech(context) { st ->
            ready = st == TextToSpeech.SUCCESS
            starting = false
            if (ready) {
                tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                    override fun onStart(id: String?) {}
                    override fun onDone(id: String?) {
                        main.post {
                            if (id == testId) finish()
                            releaseFocus(id)
                        }
                    }
                    @Deprecated("Deprecated in Java")
                    override fun onError(id: String?) {
                        main.post {
                            if (id == testId) finish()
                            releaseFocus(id)
                        }
                    }
                    override fun onStop(id: String?, interrupted: Boolean) {
                        main.post {
                            if (id == testId) finish()
                            releaseFocus(id)
                        }
                    }
                })
            }
            if (!ready) {
                try {
                    tts?.shutdown()
                } catch (_: Exception) {
                }
                tts = null
            }
            val run = waiting.toList()
            waiting.clear()
            run.forEach { it() }
        }
    }

    private fun status(lang: String): String {
        val engine = tts
        if (!ready || engine == null) return "noEngine"
        if (lang.isEmpty()) return "ok"
        return try {
            if (engine.isLanguageAvailable(Locale.forLanguageTag(lang)) >= TextToSpeech.LANG_AVAILABLE) "ok" else "noLang"
        } catch (_: Exception) {
            "noLang"
        }
    }

    private fun finish() {
        val r = listening ?: return
        listening = null
        r.success(true)
    }

    private fun speak(text: String, lang: String, volume: Float, duck: Boolean, requestedId: String? = null) {
        val engine = tts ?: return
        val id = requestedId ?: nextId()
        try {
            if (lang.isNotEmpty()) engine.setLanguage(Locale.forLanguageTag(lang))
            engine.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_NAVIGATION_GUIDANCE)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build()
            )
            requestFocus(duck)
            activeId = id
            val params = Bundle()
            params.putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, volume.coerceIn(0f, 1f))
            engine.speak(text, TextToSpeech.QUEUE_FLUSH, params, id)
        } catch (_: Exception) {
            if (id == testId) finish()
            releaseFocus(id)
        }
    }

    private fun nextId(prefix: String = "voice"): String {
        utterances++
        return "jesselicious-$prefix-$utterances"
    }

    private fun requestFocus(duck: Boolean) {
        if (!duck) {
            abandonFocus()
            return
        }
        val manager = audioManager ?: return
        if (audioFocus) return
        audioFocus = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val attributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_NAVIGATION_GUIDANCE)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                .setAudioAttributes(attributes)
                .setOnAudioFocusChangeListener(focusListener)
                .build()
            audioFocusRequest = request
            manager.requestAudioFocus(request) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        } else {
            @Suppress("DEPRECATION")
            manager.requestAudioFocus(
                focusListener,
                AudioManager.STREAM_MUSIC,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK
            ) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        }
    }

    private fun releaseFocus(id: String?) {
        if (id != activeId) return
        activeId = ""
        abandonFocus()
    }

    private fun abandonFocus() {
        if (!audioFocus) return
        val manager = audioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            audioFocusRequest?.let { manager?.abandonAudioFocusRequest(it) }
        } else {
            @Suppress("DEPRECATION")
            manager?.abandonAudioFocus(focusListener)
        }
        audioFocusRequest = null
        audioFocus = false
    }
}
