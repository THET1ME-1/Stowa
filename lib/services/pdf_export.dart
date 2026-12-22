import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/format/chart_words.dart' show chartForPrint;
import '../data/repositories/measures_repository.dart';
import '../domain/chart.dart' show ChartSpec, hasChart;
import '../domain/measures.dart' show Measure;
import '../core/fs/paths.dart' as p;
import '../core/platform.dart';
import '../core/widget_image.dart';
import '../data/providers.dart';
import '../data/repositories/items_repository.dart' show ItemFull;
import '../domain/note_blocks.dart';
import '../domain/note_numbers.dart' show withNumbers;
import 'html_render.dart';
import 'pdf_document.dart';
import 'pdf_print.dart' if (dart.library.js_interop) 'pdf_print_web.dart';

/// Чем кончилась выгрузка в PDF.
enum PdfOutcome {
  /// файл лёг, куда указали в окне «Сохранить как» (компьютер)
  saved,

  /// открылось окно «Поделиться» с файлом (телефон, iPad) или окно печати (сайт, Android без прямой записи)
  handedOver,

  /// окно сохранения закрыли
  cancelled,

  /// на Linux нет WebKitGTK
  needsWebkit,
  failed,
}

/// Просьба выгрузить заметку в PDF (Ctrl+Shift+E в рабочем пространстве): страница заметки
/// слушает и выгружает у себя. [serial] растёт на каждую.
class PdfRequest {
  const PdfRequest(this.itemId, this.serial);

  final String itemId;
  final int serial;
}

final pdfRequestProvider = NotifierProvider<PdfRequests, PdfRequest?>(PdfRequests.new);

class PdfRequests extends Notifier<PdfRequest?> {
  @override
  PdfRequest? build() => null;

  void ask(String itemId) => state = PdfRequest(itemId, (state?.serial ?? 0) + 1);
}

/// Выгрузка заметки в PDF: тесты подменяют.
final notePdfExporterProvider = Provider<Future<PdfOutcome> Function(ItemFull note, {Rect? origin})>((ref) {
  return (note, {origin}) async {
    // графики — рисунком на день выгрузки: числа берутся из всех заметок
    final all = hasChart(note.item.body) ? withNumbers(await MeasuresRepository(ref.read(databaseProvider)).all(), note.item.body) : const <Measure>[];
    return exportNotePdf(note, filesRoot: ref.read(filesRootProvider), origin: origin, chart: (spec) => chartForPrint(spec, all, now: ref.read(clockProvider)()));
  };
});

const _pdf = MethodChannel('stowa/pdf');

/// Печатает ли PDF движок WebKit: iPhone, iPad и Linux (сайт и Android — Chromium).
bool get pdfOnWebKit => !pdfPrintInBrowser && !isAndroid;

/// Заметка в PDF один в один как из Obsidian: документ HTML (`pdf_document.dart`) печатает
/// движок браузера системы — Chromium на сайте и Android, WebKit на iPhone, iPad и Linux.
/// [origin] — откуда открыть окно «Поделиться» на iPad.
Future<PdfOutcome> exportNotePdf(ItemFull note, {required Directory filesRoot, Rect? origin, String? Function(ChartSpec spec)? chart}) async {
  final item = note.item;
  final title = item.title.trim().isEmpty ? 'Stowa' : item.title.trim();
  final name = '${title.replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ').trim()}.pdf';
  final page = await obsidianPdfPage(filesRoot);
  final text = await obsidianText(filesRoot);
  final family = text.font ?? 'Onest';
  final fonts = <String, List<int>>{
    if (family == 'Onest' || family == 'Unbounded') family: (await rootBundle.load('assets/fonts/$family.ttf')).buffer.asUint8List(),
  };
  final formulas = await _formulas(item.body, (text.size ?? 16) * 1.1);
  final html = await notePdfDocument(
    title: title,
    body: item.body,
    attachmentPaths: [for (final file in note.attachments) file.path],
    filesRoot: filesRoot,
    fonts: fonts,
    math: (tex, display) => formulas['${display ? 'd' : 'i'}$tex'],
    chart: chart,
    engineZoom: pdfOnWebKit ? webkitPrintZoom : 1,
  );
  if (pdfPrintInBrowser) return await printInBrowser(html) ? PdfOutcome.handedOver : PdfOutcome.failed;
  if (isDesktop) {
    const linux = LinuxHtml();
    if (!await linux.available()) return PdfOutcome.needsWebkit;
    // окно «Сохранить как» системы; плагин пишет переданные байты — ему пустой файл, PDF ложится поверх
    final place = await FilePicker.saveFile(dialogTitle: 'Stowa', fileName: name, bytes: Uint8List(0), mimeType: 'application/pdf');
    if (place == null) return PdfOutcome.cancelled;
    final ok = await linux.pdf(html, path: place.toFilePath(), widthMm: page.widthMm, heightMm: page.heightMm, margin: page.marginMm);
    return ok ? PdfOutcome.saved : PdfOutcome.failed;
  }
  final folder = await Directory(p.join((await getTemporaryDirectory()).path, 'pdf')).create(recursive: true);
  final path = p.join(folder.path, name);
  final args = {'html': html, 'path': path, 'name': title, 'width_mm': page.widthMm, 'height_mm': page.heightMm, 'margin': page.marginMm};
  final written = await _pdf.invokeMethod<bool>('print', args).catchError((Object _) => false) ?? false;
  if (!written) {
    // Android закрыл прямую запись: окно печати системы с «Сохранить как PDF»
    if (isAndroid && (await _pdf.invokeMethod<bool>('dialog', args).catchError((Object _) => false) ?? false)) return PdfOutcome.handedOver;
    return PdfOutcome.failed;
  }
  await SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'application/pdf')], sharePositionOrigin: origin));
  return PdfOutcome.handedOver;
}

/// Формулы заметки картинками: ключ — «d» (своей строкой) или «i» (в строке) и исходник.
Future<Map<String, String>> _formulas(String body, double size) async {
  final found = <(String, bool)>{};
  void inline(String text) {
    for (final piece in parseInline(text)) {
      if (piece.math) found.add((piece.text, false));
    }
  }

  void walk(List<NoteBlock> blocks) {
    for (final block in blocks) {
      switch (block) {
        case MathBlock(:final tex):
          found.add((tex, true));
        case ParagraphBlock(:final text) || HeadingBlock(:final text) || BulletBlock(:final text) || NumberedBlock(:final text) || CheckBlock(:final text) || QuoteBlock(:final text):
          inline(text);
        case TableBlock(:final header, :final rows):
          [...header, for (final row in rows) ...row].forEach(inline);
        case CalloutBlock(:final blocks):
          walk(blocks);
        default:
          break;
      }
    }
  }

  walk(parseNoteBlocks(body));
  final images = <String, String>{};
  for (final (tex, display) in found) {
    try {
      final shot = await widgetImage(Math.tex(tex, mathStyle: display ? MathStyle.display : MathStyle.text, textStyle: TextStyle(fontSize: size, color: const Color(0xFF222222))));
      if (shot == null) continue;
      images['${display ? 'd' : 'i'}$tex'] =
          '<img src="data:image/png;base64,${base64Encode(shot.png)}" style="width:${shot.width.toStringAsFixed(1)}px;height:${shot.height.toStringAsFixed(1)}px" alt="${tex.replaceAll('"', '&quot;')}">';
    } on Object {
      // формула не разобралась — останется исходником
    }
  }
  return images;
}
