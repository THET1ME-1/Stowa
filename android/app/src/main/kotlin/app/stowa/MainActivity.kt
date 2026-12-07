package app.stowa

import android.content.Intent
import android.os.Bundle
import app.stowa.edge.registerEdgeChannel
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Главное окно. Уведомление по месту и заметка из окна виджета открывают его
 * адресом stowa://open?payload=note:…. Dart спрашивает `initial` при запуске,
 * а касания по живому приложению получает через `open`.
 * Окно на фрагментах: в нём живёт системное окно отпечатка пальца (local_auth).
 */
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null
    private var window: MethodChannel? = null
    private var pending: String? = null

    // своё окно ради результата (выбор файла, папки, фото, камера): уход в него — не уход
    // из приложения, замок после возвращения не встаёт. Dart узнаёт до того, как окно уйдёт в фон
    @Deprecated("startActivityForResult зовут плагины; переопределение ловит их все разом")
    override fun startActivityForResult(intent: Intent, requestCode: Int, options: Bundle?) {
        window?.invokeMethod("ownWindow", null)
        @Suppress("DEPRECATION")
        super.startActivityForResult(intent, requestCode, options)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        pending = actionOf(intent)
        // сохранённое не восстанавливаем: номер контейнера Flutter выдаётся заново в каждом процессе.
        // После окна виджета или «Поделиться» он другой, и восстановленный экран остаётся пустым
        super.onCreate(null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        registerVaultChannel(flutterEngine, this)
        registerPlaceChannel(flutterEngine, this)
        registerMediaChannel(flutterEngine)
        registerClipboardChannel(flutterEngine, this)
        registerPdfChannel(flutterEngine, this)
        registerHapticsChannel(flutterEngine, this)
        registerEdgeChannel(flutterEngine, this)
        // виджет-заметка: Dart отдаёт свежий widget.json после правок и смены замка (STOWA-8)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "stowa/widget").setMethodCallHandler { call, result ->
            val text = call.arguments as? String
            if (call.method == "write" && text != null) {
                NoteWidgetProvider.write(this, text)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        window = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "stowa/window")
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "stowa/launch").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "initial") {
                    result.success(pending)
                    pending = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val action = actionOf(intent) ?: return
        channel?.invokeMethod("open", action)
    }

    // stowa://open?payload=note:… — уведомление по месту или заметка из окна виджета
    private fun actionOf(intent: Intent?): String? {
        val data = intent?.data?.takeIf { it.scheme == "stowa" } ?: return null
        if (data.host == "open") return data.getQueryParameter("payload")?.let { "open:$it" }
        return data.host
    }
}
