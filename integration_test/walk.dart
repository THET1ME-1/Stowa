// Маршрут по главным экранам. Один на два места: тестовый стенд на ноутбуке
// (test/walk_route_test.dart) и настоящее приложение в симуляторе iPhone (walk_test.dart).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/app.dart';
import 'package:stowa/core/fs/paths.dart' as p;
import 'package:stowa/data/providers.dart' show filesRootProvider;
import 'package:stowa/services/pdf_document.dart' show notePdfDocument, webkitPrintZoom;
import 'package:stowa/features/item/html_block_view.dart' show cssSnippetsProvider;
import 'package:stowa/features/composer/attach_tray.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/workspace/workspace_docks.dart';
import 'package:stowa/features/workspace/workspace_shell.dart';
import 'package:stowa/features/home/note_timeline.dart';
import 'package:stowa/features/settings/settings_blocks.dart';
import 'package:stowa/l10n/app_localizations.dart';

/// Шаг маршрута: имя снимка и ошибка, если шаг не прошёл.
class WalkStep {
  const WalkStep(this.name, this.error);

  final String name;
  final String? error;
}

/// Проходит экраны с главной и после каждого шага просит снимок.
/// [wait] — как дождаться, пока экран успокоится: на стенде и на телефоне по-разному.
/// [device] — добавить шаги, которым нужен настоящий телефон: клавиатура и окно разрешения.
Future<List<WalkStep>> walkScreens(
  WidgetTester tester, {
  required Future<void> Function(String name) shot,
  required Future<void> Function() wait,
  bool device = false,
}) async {
  final l = L.of(tester.element(find.byType(Scaffold).first));
  final steps = <WalkStep>[];
  final line = find.byType(TextField);

  // на телефоне тест помнит поле, в которое печатал, и второй раз клавиатуру к нему
  // не подключает: без сброса текст после первого ухода с поля молча теряется
  Future<void> enter(String text) async {
    tester.binding.focusedEditable = null;
    await tester.enterText(line, text);
  }

  // с любого экрана на главную, строка пустая и свёрнутая
  Future<void> home() async {
    appNavigator.currentState?.popUntil((route) => route.isFirst);
    await wait();
    if (line.evaluate().length == 1) await enter('');
    // первое «назад» сворачивает редактор, второе закрывает лоток и убирает фокус
    await tester.binding.handlePopRoute();
    await tester.binding.handlePopRoute();
    await wait();
  }

  Future<void> step(String name, Future<void> Function() body) async {
    final label = '${'${steps.length + 1}'.padLeft(2, '0')}-$name';
    String? error;
    try {
      await body();
      await wait();
      error = tester.takeException()?.toString();
    } catch (caught) {
      error = '$caught';
    }
    // снимок нужен и при ошибке: на нём видно, где маршрут застрял
    await shot(label);
    steps.add(WalkStep(label, error));
    try {
      await home();
      tester.takeException();
    } catch (_) {}
  }

  // сверка по последнему слову: «#тег» из начала строка может унести в чип
  Future<void> type(String text) async {
    await enter(text);
    await wait();
    final typed = tester.widget<EditableText>(find.descendant(of: line, matching: find.byType(EditableText))).controller.text;
    if (!typed.contains(text.split(' ').last)) throw StateError('текст не попал в строку: в ней «$typed»');
  }

  Future<void> stow(String text) async {
    await type(text);
    await tester.tap(find.text(l.actionStow).last);
    await wait();
  }

  Future<void> openNote(String title) async {
    await tester.tap(find.descendant(of: find.byType(NoteTimeline), matching: find.text(title)).first);
    await wait();
  }

  Future<void> openSettings() async {
    await tester.tap(find.byTooltip(l.settingsTitle));
    await wait();
  }

  // строка настроек может лежать ниже края экрана: список прокручивается до неё
  Future<void> openSetting(String title) async {
    await openSettings();
    final row = find.widgetWithText(SettingsRow, title);
    await tester.scrollUntilVisible(row, 240, scrollable: find.byType(Scrollable).first);
    await wait();
    await tester.tap(row);
  }

  const first = 'Купить батарейки для пульта';
  // тег не последним словом: иначе строка предлагает теги, а не «Закинуть»
  const second = '#еда Рецепт борща от бабушки';

  await step('главная-пустая', () async {});
  await step('текст-в-строке', () => type(first));
  await step('закинул', () => stow(first));
  await step('заметка-с-тегом', () => stow(second));
  await step('поиск', () => type('батарейки'));
  await step('страница-заметки', () => openNote(first));
  await step('меню-заметки', () async {
    await openNote(first);
    await tester.tap(find.byTooltip(l.itemMore));
  });
  await step('правка-заметки', () async {
    await openNote(first);
    await tester.tap(find.byTooltip(l.itemEdit));
  });
  await step('на-весь-экран', () async {
    await type('# Поездка\n- [ ] паспорт\n- [ ] переходник для розетки');
    await tester.tap(find.byTooltip(l.fullExpand));
  });
  await step('каталог', () => tester.tap(find.byTooltip(l.catalogTitle)));
  await step('карта', () => tester.tap(find.byTooltip(l.mapTitle)));
  await step('настройки', openSettings);
  await step('оформление', () => openSetting(l.appearanceTitle));
  await step('разбор-ии', () => openSetting(l.settingsAi));
  await step('возвращать', () => openSetting(l.settingsReturns));
  await step('места', () async {
    await openSetting(l.settingsReturns);
    await wait();
    final row = find.widgetWithText(SettingsRow, l.placesTitle);
    await tester.scrollUntilVisible(row, 240, scrollable: find.byType(Scrollable).last);
    await tester.tap(row);
  });
  // строка «Каталога» называется именем открытого хранилища: ищется по ключу
  await step('хранилище', () async {
    await openSettings();
    await tester.tap(find.byKey(const ValueKey('settings-catalog')));
  });
  await step('корзина', () => openSetting(l.trashTitle));
  await step('бот-telegram', () => openSetting(l.tgTitle));
  await step('теги-и-правила', () => openSetting(l.settingsTooltip));
  await step('приватность', () async {
    await openSettings();
    await tester.scrollUntilVisible(find.widgetWithText(SettingsRow, l.codeCreateRow), 240, scrollable: find.byType(Scrollable).first);
  });
  await step('битые-ссылки', () => openSetting(l.deadLinksTitle));
  await step('язык', () => openSetting(l.settingsLanguage));

  // титульный лист лабораторной на HTML со сниппетом хранилища, как в Obsidian: в симуляторе
  // его рисует встроенный браузер системы, на стенде — исходником
  await step('html-титульный-лист', () async {
    final container = ProviderScope.containerOf(tester.element(line.first));
    final config = p.join(container.read(filesRootProvider).path, '.obsidian');
    Directory(p.join(config, 'snippets')).createSync(recursive: true);
    File(p.join(config, 'appearance.json')).writeAsStringSync('{"enabledCssSnippets": ["a4"]}');
    File(p.join(config, 'snippets', 'a4.css')).writeAsStringSync(_a4Css);
    container.invalidate(cssSnippetsProvider);
    await stow(_titlePage);
    await openNote('ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ');
  });
  // заметка в PDF настоящей печатью iPhone: PDF, его HTML и время лягут в артефакт прогона —
  // их сверяют с печатью того же HTML в Chromium (лист, кегль, число страниц)
  if (device) {
    await step('pdf-печать', () async {
      final container = ProviderScope.containerOf(tester.element(line.first));
      final folder = Directory(p.join(Directory.systemTemp.path, 'walk'))..createSync(recursive: true);
      final html = await notePdfDocument(
        title: 'Отчёт',
        body: '$_titlePage\n\n## Ход работы\n\nАбзац текста **жирным** и `кодом`, чтобы сверить кегль с Chromium.\n\n| Поле | Значение |\n|---|--:|\n| id | 12345 |\n\n```json\n{"id": 12345}\n```',
        attachmentPaths: const [],
        filesRoot: container.read(filesRootProvider),
        fonts: {'Onest': (await rootBundle.load('assets/fonts/Onest.ttf')).buffer.asUint8List()},
        engineZoom: webkitPrintZoom,
      );
      File(p.join(folder.path, 'lab.html')).writeAsStringSync(html);
      final started = DateTime.now();
      final ok = await const MethodChannel('stowa/pdf').invokeMethod<bool>('print', {
        'html': html,
        'path': p.join(folder.path, 'lab.pdf'),
        'name': 'Отчёт',
        'width_mm': 210.0,
        'height_mm': 297.0,
        'margin': 10.0,
      });
      File(p.join(folder.path, 'pdf.txt')).writeAsStringSync('ok=$ok ms=${DateTime.now().difference(started).inMilliseconds}\n');
    });
  }
  // касание строки поднимает настоящую клавиатуру: видно, как строка встаёт над ней
  if (device) await step('клавиатура', () => tester.tap(line));
  // дальше шаги, на которых система может спросить разрешение: её окно тест закрыть не может
  // лоток крутит ожидание, пока система отвечает про доступ и отдаёт снимки: ждём ответа до полуминуты
  await step('галерея', () async {
    await tester.tap(find.byTooltip(l.composerAttach));
    final spinner = find.descendant(of: find.byType(AttachTray), matching: find.byType(CircularProgressIndicator));
    for (var attempt = 0; attempt < 15; attempt++) {
      await wait();
      if (spinner.evaluate().isEmpty) break;
    }
  });
  if (device) await step('напоминание', () => stow('Позвонить мастеру завтра в 10'));
  return steps;
}

/// Маршрут рабочего пространства (iPad, широкое окно): строка-капсула раскрывается
/// касанием, заметки открываются вкладками, доки выезжают, окно делится. [prefix] — в
/// имени снимков («портрет», «пейзаж»); [fill] — сперва закинуть заметки (второй проход
/// после поворота идёт по тем же). Шаги не возвращаются на главную: раскладка копится,
/// как у человека.
Future<List<WalkStep>> walkWorkspace(
  WidgetTester tester, {
  required Future<void> Function(String name) shot,
  required Future<void> Function() wait,
  required String prefix,
  int numberFrom = 1,
  bool fill = true,
  bool device = false,
}) async {
  final l = L.of(tester.element(find.byType(Scaffold).first));
  final steps = <WalkStep>[];
  final line = find.descendant(of: find.byType(LineDock), matching: find.byType(TextField));
  WorkspaceController workspace() => WorkspaceScope.maybeOf(tester.element(find.byType(LineDock).first))!;

  Future<void> step(String name, Future<void> Function() body) async {
    final label = '${'${numberFrom + steps.length}'.padLeft(2, '0')}-$prefix-$name';
    String? error;
    try {
      await body();
      await wait();
      error = tester.takeException()?.toString();
    } catch (caught) {
      error = '$caught';
    }
    await shot(label);
    steps.add(WalkStep(label, error));
  }

  // капсула раскрывается в строку с полем; уже раскрытая — поле на месте
  Future<void> openLine() async {
    if (line.evaluate().isEmpty) {
      await tester.tap(find.byKey(const ValueKey('capsule')));
      await wait();
    }
    if (line.evaluate().isEmpty) throw StateError('строка не раскрылась');
  }

  Future<void> stow(String text) async {
    await openLine();
    tester.binding.focusedEditable = null;
    await tester.enterText(line, text);
    await wait();
    await tester.tap(find.text(l.actionStow).last);
    await wait();
  }

  // док, которому нет места рядом с окнами, выезжает поверх по кнопке; стоящий в строку не трогаем
  Future<void> showDock(Type dock, String tooltip) async {
    if (find.byType(dock).hitTestable().evaluate().isNotEmpty) return;
    await tester.tap(find.byTooltip(tooltip));
    await wait();
    if (find.byType(dock).hitTestable().evaluate().isEmpty) throw StateError('панель не выехала');
  }

  // выехавший поверх док убирает касание мимо
  Future<void> hideDrawers() async {
    final scrim = find.byKey(const ValueKey('drawer-scrim')).hitTestable();
    if (scrim.evaluate().isNotEmpty) {
      await tester.tapAt(tester.getRect(scrim).center);
      await wait();
    }
  }

  await step('главная', () async {});
  if (fill) {
    await step('закинул', () async {
      await stow('Купить батарейки для пульта');
      await stow('#еда Рецепт борща от бабушки');
    });
  }
  await step('заметка-вкладкой', () async {
    await tester.binding.handlePopRoute();
    await wait();
    await tester.tap(find.text('Купить батарейки для пульта').first);
  });
  await step('левая-панель', () => showDock(LeftDock, l.wsLeftDock));
  await step('правая-панель', () async {
    await hideDrawers();
    await showDock(RightDock, l.wsRightDock);
  });
  // кнопкой в шапке окна, как человек: узкое окно не делится, а говорит об этом плашкой
  await step('деление-окна', () async {
    await hideDrawers();
    final panes = workspace().workspace.panes.length;
    await tester.tap(find.byTooltip(l.wsSplitRight).last);
    await wait();
    if (workspace().workspace.panes.length == panes && find.text(l.wsNoRoomToSplit).evaluate().isEmpty) throw StateError('окно не поделилось и не сказало почему');
  });
  await step('настройки-вкладкой', () => tester.tap(find.byTooltip(l.settingsTitle).first));
  // касание капсулы поднимает настоящую клавиатуру: строка встаёт над ней, окна стоят
  if (device) await step('клавиатура', openLine);
  return steps;
}

// титульный лист как в лабораторных хозяина (College, `.obsidian/snippets/a4.css`), покороче
const _titlePage = '''<div class="a4">
<div class="header"><h2>ГОСУДАРСТВЕННЫЙ УНИВЕРСИТЕТ</h2></div>
<div class="center"><h1>Работа в классе</h1><h2>Тестирование API</h2></div>
<div class="bottom-left"><div>Дисциплина:</div><div>Тестирование</div></div>
</div>

## Задание
Проверить запросы.''';

const _a4Css = '''.a4{width:100%;height:600px;position:relative;box-sizing:border-box;overflow:hidden}
.a4 h1,.a4 h2,.a4 p{margin:0;padding:0}
.a4 .header{position:absolute;top:10mm;left:50%;transform:translateX(-50%);text-align:center;width:90%}
.a4 .center{position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);text-align:center;width:90%}
.a4 .bottom-left{position:absolute;bottom:0;width:90%}''';
