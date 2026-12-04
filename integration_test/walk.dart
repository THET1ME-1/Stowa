// Маршрут по главным экранам. Один на два места: тестовый стенд на ноутбуке
// (test/walk_route_test.dart) и настоящее приложение в симуляторе iPhone (walk_test.dart).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/app.dart';
import 'package:stowa/features/composer/attach_tray.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/workspace/workspace_docks.dart';
import 'package:stowa/features/workspace/workspace_model.dart';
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
  await step('деление-окна', () async {
    await hideDrawers();
    final ws = workspace();
    ws.update((layout) => layout.split(layout.focusedId, WsAxis.row));
  });
  await step('настройки-вкладкой', () => tester.tap(find.byTooltip(l.settingsTitle).first));
  // касание капсулы поднимает настоящую клавиатуру: строка встаёт над ней, окна стоят
  if (device) await step('клавиатура', openLine);
  return steps;
}

/// Повернуть iPad и дождаться нового размера окна. Поворачивает само приложение: у simctl
/// команды поворота нет. Не повернулось за 10 секунд — ошибка шага.
Future<void> rotateTo(WidgetTester tester, {required bool landscape, required Future<void> Function() wait}) async {
  await SystemChrome.setPreferredOrientations(landscape ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight] : [DeviceOrientation.portraitUp]);
  for (var tick = 0; tick < 40; tick++) {
    final size = tester.view.physicalSize;
    if ((size.width > size.height) == landscape) {
      await wait();
      return;
    }
    await tester.pump(const Duration(milliseconds: 250));
  }
  throw StateError('окно не повернулось: ${tester.view.physicalSize}');
}
