package app.stowa

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Context
import android.print.PdfFile
import android.print.PrintAttributes
import android.print.PrintManager
import android.webkit.WebView
import android.webkit.WebViewClient
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Заметка в PDF (канал `stowa/pdf`): документ HTML печатает WebView вне экрана — тот же
 * Chromium, что печатает PDF у Obsidian; лист и поля документ задаёт сам (`@page`).
 * `print` пишет файл без окна печати и отвечает true; не вышло (ошибка печати или система
 * закрыла доступ) — false, и Dart зовёт `dialog`: окно печати системы с «Сохранить как PDF».
 * Скрипты документа запрещены его CSP (`script-src 'none'`); JavaScript в WebView включён только
 * затем, чтобы спросить у страницы, догрузились ли шрифты: Chromium не рисует текст, пока шрифт
 * грузится, и PDF, снятый сразу после загрузки, выходил без текста.
 */
fun registerPdfChannel(engine: FlutterEngine, activity: Activity) {
    // WebView живёт, пока печатается: иначе его соберёт сборщик мусора посреди работы
    val busy = mutableSetOf<WebView>()
    MethodChannel(engine.dartExecutor.binaryMessenger, "stowa/pdf").setMethodCallHandler { call, result ->
        val html = call.argument<String>("html")
        if (html == null || (call.method != "print" && call.method != "dialog")) {
            result.notImplemented()
            return@setMethodCallHandler
        }
        val name = call.argument<String>("name") ?: "Stowa"
        val width = call.argument<Double>("width_mm") ?: 210.0
        val height = call.argument<Double>("height_mm") ?: 297.0
        val attributes = PrintAttributes.Builder()
            .setMediaSize(PrintAttributes.MediaSize("stowa", name, mils(width), mils(height)))
            .setResolution(PrintAttributes.Resolution("pdf", "pdf", 300, 300))
            .setMinMargins(PrintAttributes.Margins.NO_MARGINS)
            .build()
        val view = page(activity)
        busy += view
        view.webViewClient = object : WebViewClient() {
            private var done = false

            override fun onPageFinished(page: WebView, url: String?) {
                if (done) return
                done = true
                afterFonts(page, System.currentTimeMillis() + 5000) { print(page) }
            }

            private fun print(page: WebView) {
                val adapter = page.createPrintDocumentAdapter(name)
                if (call.method == "dialog") {
                    val manager = activity.getSystemService(Context.PRINT_SERVICE) as PrintManager
                    manager.print(name, adapter, attributes)
                    busy -= page
                    result.success(true)
                    return
                }
                val path = call.argument<String>("path")
                if (path == null) {
                    busy -= page
                    result.success(false)
                    return
                }
                try {
                    PdfFile.write(adapter, attributes, File(path)) { ok ->
                        busy -= page
                        result.success(ok)
                    }
                } catch (error: Throwable) {
                    busy -= page
                    result.success(false)
                }
            }
        }
        view.loadDataWithBaseURL("file:///", html, "text/html", "utf-8", null)
    }
}

@SuppressLint("SetJavaScriptEnabled")
private fun page(activity: Activity): WebView = WebView(activity).apply {
    settings.javaScriptEnabled = true
    settings.allowFileAccess = false
}

/** Ждёт `document.fonts.status == "loaded"`, но не дольше [deadline]; страница не ответила — печать по сроку. */
private fun afterFonts(view: WebView, deadline: Long, then: () -> Unit) {
    view.evaluateJavascript("document.fonts.status") { status ->
        if (status == "\"loaded\"" || System.currentTimeMillis() > deadline) {
            then()
        } else {
            view.postDelayed({ afterFonts(view, deadline, then) }, 50)
        }
    }
}

private fun mils(mm: Double): Int = (mm / 25.4 * 1000).toInt()
