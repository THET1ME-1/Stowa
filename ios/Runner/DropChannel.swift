import Flutter
import UIKit
import UniformTypeIdentifiers

/// Канал `stowa/drop`: файлы, брошенные на окно iPad (из «Файлов», Фото, другого приложения
/// в Split View). Пара к lib/core/fs/drop_source.dart.
///
/// `desktop_drop` iOS не умеет, поэтому бросок ловит `UIDropInteraction` на окне. Файл
/// копируется в папку, которую назвал Dart (`start`), — внутри `tmp` приложения, откуда
/// сохранение его переносит. Файл из iCloud, ещё не скачанный, `loadFileRepresentation`
/// сперва докачивает. Точки — в координатах окна: вид Flutter его заполняет, это его точки.
/// Dart получает `over {x, y}`, пока файл несут, `left`, `failed {count, x, y}` и
/// `drop {paths, texts, x, y}`: текст и ссылка из Safari или Заметок идут строкой, а не файлом.
final class DropChannel: NSObject, UIDropInteractionDelegate {
  /// Обработчик живёт, пока живёт приложение: окно держит делегата слабо.
  private static var shared: DropChannel?

  private var channel: FlutterMethodChannel?
  private var folder: URL?
  private var attached = Set<ObjectIdentifier>()

  static func register(_ registry: FlutterPluginRegistry) {
    guard let messenger = registry.registrar(forPlugin: "StowaDrop")?.messenger() else { return }
    let drop = DropChannel()
    let channel = FlutterMethodChannel(name: "stowa/drop", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "start", let path = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      drop.folder = URL(fileURLWithPath: path, isDirectory: true)
      drop.attachToWindows()
      result(nil)
    }
    drop.channel = channel
    // окно сцены появляется позже регистрации; новые окна (вторая сцена iPad) — тоже
    NotificationCenter.default.addObserver(forName: UIScene.didActivateNotification, object: nil, queue: .main) { _ in
      drop.attachToWindows()
    }
    shared = drop
  }

  private func attachToWindows() {
    for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
      for window in scene.windows where !attached.contains(ObjectIdentifier(window)) {
        window.addInteraction(UIDropInteraction(delegate: self))
        attached.insert(ObjectIdentifier(window))
      }
    }
  }

  // MARK: - UIDropInteractionDelegate

  func dropInteraction(_ interaction: UIDropInteraction, canHandle session: UIDropSession) -> Bool {
    folder != nil && session.hasItemsConforming(toTypeIdentifiers: [UTType.data.identifier, UTType.url.identifier, UTType.plainText.identifier])
  }

  func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: UIDropSession) -> UIDropProposal {
    if let view = interaction.view {
      let point = session.location(in: view)
      channel?.invokeMethod("over", arguments: ["x": point.x, "y": point.y])
    }
    return UIDropProposal(operation: .copy)
  }

  func dropInteraction(_ interaction: UIDropInteraction, sessionDidExit session: UIDropSession) {
    channel?.invokeMethod("left", arguments: nil)
  }

  func dropInteraction(_ interaction: UIDropInteraction, performDrop session: UIDropSession) {
    guard let folder, let view = interaction.view else { return }
    let point = session.location(in: view)
    let batch = folder.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try? FileManager.default.createDirectory(at: batch, withIntermediateDirectories: true)
    let collected = Collected(count: session.items.count)
    let group = DispatchGroup()
    for (index, item) in session.items.enumerated() {
      let provider = item.itemProvider
      // текст и ссылка (не файл из «Файлов»): строкой — из них выйдет заметка, а не файл .txt
      if DropChannel.isText(provider) {
        group.enter()
        DropChannel.loadText(provider) { text in
          defer { group.leave() }
          if let text, !text.isEmpty { collected.putText(text, at: index) } else { collected.fail() }
        }
        continue
      }
      // первый тип, который файл: у фото это сама картинка, у документа — его формат
      guard let type = provider.registeredTypeIdentifiers.first(where: { UTType($0)?.conforms(to: .data) == true }) else {
        collected.fail()
        continue
      }
      group.enter()
      provider.loadFileRepresentation(forTypeIdentifier: type) { url, _ in
        defer { group.leave() }
        // файл системы живёт только внутри этого вызова: копия — к себе
        guard let url else {
          collected.fail()
          return
        }
        // у каждого файла своя папка: файлы читаются разом в разных потоках, и два с одним
        // именем иначе получали один путь — второй терялся (ревью 04.12.2026)
        let own = batch.appendingPathComponent(String(index), isDirectory: true)
        let target = own.appendingPathComponent(DropChannel.name(provider.suggestedName, url: url, type: type))
        do {
          try FileManager.default.createDirectory(at: own, withIntermediateDirectories: true)
          try FileManager.default.copyItem(at: url, to: target)
          collected.put(target.path, at: index)
        } catch {
          collected.fail()
        }
      }
    }
    group.notify(queue: .main) { [weak self] in
      let (paths, texts, failed) = collected.result()
      // «не прочиталось» — с точкой: плашку покажет зона, над которой отпустили, или главная
      if failed > 0 { self?.channel?.invokeMethod("failed", arguments: ["count": failed, "x": point.x, "y": point.y]) }
      if paths.isEmpty && texts.isEmpty {
        try? FileManager.default.removeItem(at: batch)
        self?.channel?.invokeMethod("left", arguments: nil)
      } else {
        if paths.isEmpty { try? FileManager.default.removeItem(at: batch) }
        self?.channel?.invokeMethod("drop", arguments: ["paths": paths, "texts": texts, "x": point.x, "y": point.y])
      }
    }
  }

  /// Имя файла: как у источника, с расширением. У фото из «Фото» имя бывает без него.
  private static func name(_ suggested: String?, url: URL, type: String) -> String {
    let own = url.lastPathComponent
    if !own.isEmpty, !url.pathExtension.isEmpty { return own }
    let base = (suggested?.isEmpty == false ? suggested! : (own.isEmpty ? "file" : own))
    guard let ext = UTType(type)?.preferredFilenameExtension else { return base }
    return base.hasSuffix(".\(ext)") ? base : "\(base).\(ext)"
  }

  /// Текст или ссылка, а не файл: у файла из «Файлов» есть адрес файла, у фото — картинка.
  private static func isText(_ provider: NSItemProvider) -> Bool {
    if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) { return false }
    let types = provider.registeredTypeIdentifiers.compactMap { UTType($0) }
    if types.contains(where: { $0.conforms(to: .image) || $0.conforms(to: .audiovisualContent) || $0.conforms(to: .pdf) }) { return false }
    return provider.canLoadObject(ofClass: URL.self) || provider.canLoadObject(ofClass: NSString.self)
  }

  /// Ссылка — её адрес, текст — сам текст.
  private static func loadText(_ provider: NSItemProvider, done: @escaping (String?) -> Void) {
    if provider.canLoadObject(ofClass: URL.self) {
      _ = provider.loadObject(ofClass: URL.self) { url, _ in
        if let url, !url.isFileURL { done(url.absoluteString) } else { done(nil) }
      }
      return
    }
    _ = provider.loadObject(ofClass: NSString.self) { text, _ in
      done((text as? NSString).map { String($0) })
    }
  }
}

/// Что собралось из броска: пути по порядку файлов и сколько не прочиталось. Файлы
/// читаются в разных потоках, поэтому под замком.
private final class Collected {
  private let lock = NSLock()
  private var slots: [String?]
  private var texts: [String?]
  private var failed = 0

  init(count: Int) {
    slots = Array(repeating: nil, count: count)
    texts = Array(repeating: nil, count: count)
  }

  func put(_ path: String, at index: Int) {
    lock.lock()
    slots[index] = path
    lock.unlock()
  }

  func putText(_ text: String, at index: Int) {
    lock.lock()
    texts[index] = text
    lock.unlock()
  }

  func fail() {
    lock.lock()
    failed += 1
    lock.unlock()
  }

  func result() -> ([String], [String], Int) {
    lock.lock()
    defer { lock.unlock() }
    return (slots.compactMap { $0 }, texts.compactMap { $0 }, failed)
  }
}
