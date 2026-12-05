import Flutter
import UIKit
import WebKit

/// Заметка в PDF (канал `stowa/pdf`): документ HTML грузит WKWebView вне экрана, листы режет
/// печать системы (`UIPrintPageRenderer` с форматом страницы) — так соблюдаются разрывы листа
/// из CSS хранилища. Лист и поля приходят из Dart: WebKit поля из `@page` не берёт. Скрипты
/// документа выключены. Отвечает true, когда файл записан по `path`.
final class PdfChannel: NSObject, WKNavigationDelegate {
  private static var shared: PdfChannel?

  private var jobs: [ObjectIdentifier: (WKWebView, FlutterResult, [String: Any])] = [:]

  static func register(_ registry: FlutterPluginRegistry) {
    guard let messenger = registry.registrar(forPlugin: "StowaPdf")?.messenger() else { return }
    let pdf = PdfChannel()
    shared = pdf
    FlutterMethodChannel(name: "stowa/pdf", binaryMessenger: messenger).setMethodCallHandler { call, result in
      guard call.method == "print", let args = call.arguments as? [String: Any], let html = args["html"] as? String, args["path"] is String else {
        result(FlutterMethodNotImplemented)
        return
      }
      pdf.start(html: html, args: args, result: result)
    }
  }

  private func start(html: String, args: [String: Any], result: @escaping FlutterResult) {
    let configuration = WKWebViewConfiguration()
    configuration.defaultWebpagePreferences.allowsContentJavaScript = false
    // ширина окна — ширина листа без полей в точках CSS: текст переносится так же, как на листе
    let (width, _, margin) = sheet(args)
    // за краем экрана, но в окне: без окна WebKit не раскладывает страницу для печати
    let view = WKWebView(frame: CGRect(x: -20000, y: 0, width: width - 2 * margin, height: 800), configuration: configuration)
    view.navigationDelegate = self
    let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
    window?.addSubview(view)
    jobs[ObjectIdentifier(view)] = (view, result, args)
    view.loadHTMLString(html, baseURL: nil)
  }

  // лист и поля в точках PDF (1/72 дюйма) из миллиметров
  private func sheet(_ args: [String: Any]) -> (CGFloat, CGFloat, CGFloat) {
    func points(_ key: String, _ fallback: Double) -> CGFloat { CGFloat((args[key] as? Double) ?? fallback) / 25.4 * 72 }
    return (points("width_mm", 210), points("height_mm", 297), points("margin", 10))
  }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    afterFonts(webView, deadline: Date().addingTimeInterval(5)) { [weak self] in self?.print(webView) }
  }

  /// WebKit не рисует текст, пока шрифт из `data:` грузится: печать ждёт `document.fonts`, не дольше
  /// [deadline]. Скрипт зовёт само приложение — скриптам страницы он не нужен (они выключены).
  private func afterFonts(_ view: WKWebView, deadline: Date, then: @escaping () -> Void) {
    view.evaluateJavaScript("document.fonts.status") { status, _ in
      if (status as? String) == "loaded" || Date() > deadline {
        then()
      } else {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { self.afterFonts(view, deadline: deadline, then: then) }
      }
    }
  }

  private func print(_ webView: WKWebView) {
    guard let job = jobs.removeValue(forKey: ObjectIdentifier(webView)) else { return }
    let (view, result, args) = job
    guard let path = args["path"] as? String else {
      view.removeFromSuperview()
      result(false)
      return
    }
    // масштаб как у Chromium даёт `zoom` документа (webkitPrintZoom в Dart): WebKit сам вёрстывает
    // лист на ширине ×1,25. Свои поля у форматтера сняты — поля листа только наши
    let (width, height, margin) = sheet(args)
    let paper = CGRect(x: 0, y: 0, width: width, height: height)
    let formatter = view.viewPrintFormatter()
    formatter.perPageContentInsets = .zero
    let renderer = UIPrintPageRenderer()
    renderer.addPrintFormatter(formatter, startingAtPageAt: 0)
    renderer.setValue(NSValue(cgRect: paper), forKey: "paperRect")
    renderer.setValue(NSValue(cgRect: paper.insetBy(dx: margin, dy: margin)), forKey: "printableRect")
    let data = NSMutableData()
    UIGraphicsBeginPDFContextToData(data, paper, nil)
    renderer.prepare(forDrawingPages: NSRange(location: 0, length: renderer.numberOfPages))
    for page in 0..<renderer.numberOfPages {
      UIGraphicsBeginPDFPage()
      renderer.drawPage(at: page, in: UIGraphicsGetPDFContextBounds())
    }
    UIGraphicsEndPDFContext()
    view.removeFromSuperview()
    result(data.write(toFile: path, atomically: true))
  }

  func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
    webView.removeFromSuperview()
    jobs.removeValue(forKey: ObjectIdentifier(webView))?.1(false)
  }

  func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
    webView.removeFromSuperview()
    jobs.removeValue(forKey: ObjectIdentifier(webView))?.1(false)
  }
}
