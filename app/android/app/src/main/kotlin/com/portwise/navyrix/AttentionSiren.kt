package com.portwise.navyrix

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import kotlin.math.PI
import kotlin.math.sin

/** Non-musical alert. No microphone, volume override or background service. */
internal class AttentionSiren {
    private var track: AudioTrack? = null

    fun start(context: Context): Boolean {
        stop()
        return runCatching {
            val manager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
            check(manager.getStreamVolume(AudioManager.STREAM_MUSIC) > 0)
            val rate = 24000
            var phase = 0.0
            val samples = ShortArray(rate) { i ->
                val hz = 920 + 300 * sin(2 * PI * i / rate)
                phase += 2 * PI * hz / rate
                (sin(phase) * 23000).toInt().toShort()
            }
            val audio = AudioTrack.Builder()
                .setAudioAttributes(AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
                .setAudioFormat(AudioFormat.Builder().setSampleRate(rate)
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
                .setTransferMode(AudioTrack.MODE_STATIC)
                .setBufferSizeInBytes(2 * samples.size).build()
            track = audio
            check(audio.write(samples, 0, samples.size) == samples.size)
            check(audio.setLoopPoints(0, samples.size, -1) == AudioTrack.SUCCESS)
            audio.play()
            check(audio.playState == AudioTrack.PLAYSTATE_PLAYING)
            true
        }.getOrElse { stop(); false }
    }

    fun stop() {
        val audio = track ?: return
        track = null
        runCatching { audio.stop() }
        audio.release()
    }
}
