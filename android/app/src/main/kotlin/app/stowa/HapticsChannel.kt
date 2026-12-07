package app.stowa

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Канал `stowa/haptics`: узор вибрации от `lib/core/haptics.dart` одним вызовом.
 *
 * Узор — импульсы `kind` (tick, click, thud, rise), `strength` 0…1 и `at`, начало в мс от
 * первого. На Android 12+ с поддержкой примитивов — `VibrationEffect.Composition`: мотор
 * телефона играет их сам, ровно и с силой. Нет нужного примитива — ближайший (глухого удара
 * нет на многих Pixel — щелчок); нет и щелчка — волна силы `createWaveform`, без силы — длиной.
 *
 * Вибрация касания: Android 13+ сам глушит её по «Отклику на касание» (`USAGE_TOUCH`),
 * на старых смотрим настройку сами. Канал заводится в каждом движке, где есть экраны
 * с удалением: главное окно, «Поделиться», окно виджета, полка и стикер «Под рукой».
 */
fun registerHapticsChannel(engine: FlutterEngine, context: Context) {
    val player = HapticsPlayer(context.applicationContext)
    MethodChannel(engine.dartExecutor.binaryMessenger, "stowa/haptics").setMethodCallHandler { call, result ->
        when (call.method) {
            "play" -> {
                // вибрация не должна ронять действие, ради которого она играет
                runCatching { player.play(stepsOf(call.arguments)) }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}

class HapticStep(val kind: String, val strength: Float, val at: Int)

private fun stepsOf(arguments: Any?): List<HapticStep> =
    (arguments as? List<*>).orEmpty().mapNotNull { raw ->
        val step = raw as? Map<*, *> ?: return@mapNotNull null
        HapticStep(
            kind = step["kind"] as? String ?: return@mapNotNull null,
            strength = ((step["strength"] as? Number)?.toFloat() ?: 1f).coerceIn(0f, 1f),
            at = (step["at"] as? Number)?.toInt() ?: 0,
        )
    }

class HapticsPlayer(private val context: Context) {
    private val vibrator: Vibrator? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            context.getSystemService(Vibrator::class.java)
        }

    fun play(steps: List<HapticStep>) {
        val vibrator = vibrator ?: return
        if (steps.isEmpty() || !vibrator.hasVibrator()) return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU && !touchFeedbackOn()) return
        val effect = composed(vibrator, steps) ?: waveform(vibrator, steps)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            vibrator.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(effect, sonification)
        }
    }

    private fun touchFeedbackOn(): Boolean =
        Settings.System.getInt(context.contentResolver, Settings.System.HAPTIC_FEEDBACK_ENABLED, 1) != 0

    // примитивы мотора: на каждый вид — желанный и запасные по порядку
    private fun composed(vibrator: Vibrator, steps: List<HapticStep>): VibrationEffect? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return null
        val primitives = steps.map { step -> primitiveFor(vibrator, step.kind) ?: return null }
        val lengths = vibrator.getPrimitiveDurations(*primitives.toIntArray())
        val composition = VibrationEffect.startComposition()
        var end = 0
        steps.forEachIndexed { index, step ->
            // задержка Composition считается от конца прошлого импульса, а не от его начала
            val delay = if (index == 0) 0 else max(0, step.at - end)
            composition.addPrimitive(primitives[index], max(step.strength, 0.05f), delay)
            end = max(end + delay, step.at) + lengths[index]
        }
        return composition.compose()
    }

    private fun primitiveFor(vibrator: Vibrator, kind: String): Int? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return null
        val wanted = when (kind) {
            "tick" -> intArrayOf(VibrationEffect.Composition.PRIMITIVE_TICK, VibrationEffect.Composition.PRIMITIVE_CLICK)
            "thud" -> intArrayOf(VibrationEffect.Composition.PRIMITIVE_THUD, VibrationEffect.Composition.PRIMITIVE_CLICK)
            "rise" -> intArrayOf(VibrationEffect.Composition.PRIMITIVE_QUICK_RISE, VibrationEffect.Composition.PRIMITIVE_CLICK)
            else -> intArrayOf(VibrationEffect.Composition.PRIMITIVE_CLICK)
        }
        return wanted.firstOrNull { vibrator.areAllPrimitivesSupported(it) }
    }

    // мотор без примитивов: импульсы включением, сила — амплитудой, где она есть
    private fun waveform(vibrator: Vibrator, steps: List<HapticStep>): VibrationEffect {
        val withStrength = vibrator.hasAmplitudeControl()
        val timings = mutableListOf<Long>()
        val amplitudes = mutableListOf<Int>()
        var end = 0
        steps.forEachIndexed { index, step ->
            // пауза между импульсами есть всегда, хоть нулевая: иначе без силы два импульса
            // слились бы в один, а волна «пауза, импульс» сбилась бы с чередования
            val gap = max(0, step.at - end)
            if (index > 0 || gap > 0) {
                timings += gap.toLong()
                amplitudes += 0
            }
            val (pulse, loudness) = when (step.kind) {
                "tick" -> 14 to 0.45f
                "thud" -> 40 to 1f
                "rise" -> 45 to 0.65f
                else -> 22 to 0.8f
            }
            // без силы слабый импульс — короче
            val length = if (withStrength) pulse else max(12, (pulse * (0.5f + step.strength / 2)).roundToInt())
            timings += length.toLong()
            amplitudes += if (withStrength) (255 * loudness * step.strength).roundToInt().coerceIn(1, 255) else 255
            end = max(end, step.at) + length
        }
        return if (withStrength) {
            VibrationEffect.createWaveform(timings.toLongArray(), amplitudes.toIntArray(), -1)
        } else {
            // без силы волна: пауза, импульс, пауза… — первым идёт ожидание
            val onOff = mutableListOf<Long>()
            if (amplitudes.first() > 0) onOff += 0L
            onOff += timings
            VibrationEffect.createWaveform(onOff.toLongArray(), -1)
        }
    }

    private companion object {
        val sonification: AudioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
    }
}
