package android.print

import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import java.io.File

/**
 * Печать документа WebView прямо в файл PDF, без окна печати системы. Обратные вызовы
 * печати Android открывает только своему пакету — поэтому файл лежит в `android.print`.
 * Если система такой доступ запретит, вызов бросит ошибку, и Stowa откроет обычное окно
 * печати («Сохранить как PDF»).
 */
object PdfFile {
    fun write(adapter: PrintDocumentAdapter, attributes: PrintAttributes, file: File, done: (Boolean) -> Unit) {
        adapter.onStart()
        adapter.onLayout(null, attributes, CancellationSignal(), object : PrintDocumentAdapter.LayoutResultCallback() {
            override fun onLayoutFinished(info: PrintDocumentInfo?, changed: Boolean) {
                val descriptor = ParcelFileDescriptor.open(
                    file,
                    ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_TRUNCATE or ParcelFileDescriptor.MODE_READ_WRITE,
                )
                adapter.onWrite(arrayOf(PageRange.ALL_PAGES), descriptor, CancellationSignal(), object : PrintDocumentAdapter.WriteResultCallback() {
                    override fun onWriteFinished(pages: Array<out PageRange>?) {
                        descriptor.close()
                        adapter.onFinish()
                        done(true)
                    }

                    override fun onWriteFailed(error: CharSequence?) {
                        descriptor.close()
                        adapter.onFinish()
                        done(false)
                    }

                    override fun onWriteCancelled() {
                        descriptor.close()
                        adapter.onFinish()
                        done(false)
                    }
                })
            }

            override fun onLayoutFailed(error: CharSequence?) {
                adapter.onFinish()
                done(false)
            }

            override fun onLayoutCancelled() {
                adapter.onFinish()
                done(false)
            }
        }, null)
    }
}
