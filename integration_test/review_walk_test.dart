// Ролик для проверяющего App Store: настоящее приложение в симуляторе iPhone проходит всё, для
// чего просит разрешения, с подписью на кадре. Снимает прогон (.github/workflows/ios.yml, вход
// video: true): `simctl io recordVideo` вокруг этого маршрута, системные окна разрешений нажимает
// AXe по подписям — так в ролике видно, когда и зачем каждое окно появляется.
//
// Сборка: flutter build ios --simulator --debug --target=integration_test/review_walk_test.dart
// Что прогон делает по просьбе маршрута (файл «<имя>.request» во временной папке):
//   away — свернуть приложение, увести место за 2 км и вернуть: напоминание у места срабатывает
//          при закрытом приложении, AXe нажимает уведомление, и приложение открывается снова.
// Почта и код проверяющего приходят ключами запуска (STOWA_REVIEW_EMAIL, STOWA_REVIEW_CODE).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stowa/app.dart';
import 'package:stowa/features/composer/line_dock.dart';
import 'package:stowa/features/home/note_timeline.dart';
import 'package:stowa/l10n/app_localizations.dart';
import 'package:stowa/main.dart' as app;

const _email = String.fromEnvironment('STOWA_REVIEW_EMAIL');
const _code = String.fromEnvironment('STOWA_REVIEW_CODE');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('ролик для проверки', (tester) async {
    final folder = Directory('${Directory.systemTemp.path}/review')..createSync(recursive: true);
    final lines = <String>[];
    void finish() => File('${folder.path}/result.txt').writeAsStringSync([...lines, 'done', ''].join('\n'));

    Future<void> wait([int seconds = 2]) async {
      for (var frame = 0; frame < seconds * 4; frame++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    // подпись поверх приложения: верх экрана, тёмная плашка
    final caption = ValueNotifier<String>('');
    OverlayEntry? entry;
    void say(String text) {
      caption.value = text;
      if (entry != null) return;
      entry = OverlayEntry(
        builder: (context) => Positioned(
          top: MediaQuery.paddingOf(context).top + 6,
          left: 12,
          right: 12,
          child: IgnorePointer(
            child: ValueListenableBuilder<String>(
              valueListenable: caption,
              builder: (context, text, _) => text.isEmpty
                  ? const SizedBox.shrink()
                  : DecoratedBox(
                      decoration: BoxDecoration(color: const Color(0xE6101114), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFFFD54F), width: 1.5)),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
                        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, height: 1.3, decoration: TextDecoration.none)),
                      ),
                    ),
            ),
          ),
        ),
      );
      appNavigator.currentState!.overlay!.insert(entry!);
    }

    // просьба к прогону и ожидание, пока он её выполнит (файл исчезнет); [text] — что ему знать
    Future<bool> ask(String name, {int seconds = 180, String text = ''}) async {
      final request = File('${folder.path}/$name.request')..writeAsStringSync(text);
      for (var tick = 0; tick < seconds * 4 && request.existsSync(); tick++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      return !request.existsSync();
    }

    // итог пишется после каждого шага: прогон видит, где маршрут, даже если дальше он встанет
    void progress() => File('${folder.path}/progress.txt').writeAsStringSync([...lines, ''].join('\n'));

    Future<void> step(String name, Future<void> Function() body) async {
      try {
        await body();
        lines.add('ok $name');
      } catch (error) {
        lines.add('FAIL $name: ${'$error'.split('\n').first}');
      }
      tester.takeException();
      progress();
      await ask('shot-${lines.length}', seconds: 30);
    }

    // пока висит системное окно разрешения, приложение не «resumed», и касание ушло бы в окно:
    // ждём, пока прогон его нажмёт. Окна уведомлений в дереве экрана AXe временами нет вовсе
    // (прогоны 47379643415, 47430857354: висело минутами) — тогда раз в 8 с просим прогон
    // нажать по месту его кнопки (просьба nudge). [alert] — какое окно ждём: у окон уведомлений,
    // микрофона и фото кнопки в разных местах (прогон 47500783467: окно микрофона висело 80 с)
    Future<void> whenFree({int seconds = 40, String alert = 'notifications'}) async {
      var covered = 0;
      for (var tick = 0; tick < seconds * 4 && tester.binding.lifecycleState != AppLifecycleState.resumed; tick++) {
        await tester.pump(const Duration(milliseconds: 250));
        if (++covered % 20 == 0) await ask('nudge', seconds: 10, text: alert);
      }
    }

    // касание, после которого должно появиться [expect]. Системное окно разрешения могло
    // всплыть в тот же миг и забрать касание; AXe его закрывает — пробуем ещё раз
    Future<void> tapUntil(Finder target, Finder expect) async {
      for (var attempt = 0; attempt < 6; attempt++) {
        await whenFree();
        if (target.evaluate().isNotEmpty) await tester.tap(target.first);
        await wait(2);
        if (expect.evaluate().isNotEmpty) return;
      }
      throw StateError('не открылось: $expect');
    }

    // на устройстве тест помнит поле, куда печатал: без сброса второй ввод молча теряется
    Future<void> type(Finder field, String text) async {
      tester.binding.focusedEditable = null;
      await tester.tap(field);
      await wait(1);
      tester.binding.focusedEditable = null;
      await tester.enterText(field, text);
    }

    Future<void> home() async {
      appNavigator.currentState?.popUntil((route) => route.isFirst);
      await wait(1);
    }

    late L l;
    try {
      await app.main();
      for (var tick = 0; tick < 240 && find.byType(LineDock).evaluate().isEmpty; tick++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      await wait();
      l = L.of(tester.element(find.byType(LineDock).first));
      // вход — до записи: ролик открытый, код проверяющего в кадр не попадает
      await step('вход', () async {
        await tapUntil(find.byTooltip(l.settingsTitle), find.byKey(const ValueKey('settings-sign-in')));
        await tapUntil(find.byKey(const ValueKey('settings-sign-in')), find.byKey(const ValueKey('sync-email')));
        final code = find.byKey(const ValueKey('sync-code'));
        // сервер иногда отвечает не сразу, а поле почты могло не принять текст с первого раза
        for (var attempt = 0; attempt < 4 && code.evaluate().isEmpty; attempt++) {
          await type(find.byKey(const ValueKey('sync-email')), _email);
          await wait(1);
          await tester.tap(find.byKey(const ValueKey('sync-get-code')));
          for (var tick = 0; tick < 10 && code.evaluate().isEmpty; tick++) {
            await wait(1);
          }
        }
        await type(code, _code);
        await wait(2);
        // шесть цифр форма отправляет сама; кнопка нужна, только если не успела
        final signIn = find.byKey(const ValueKey('sync-sign-in'));
        if (signIn.evaluate().isNotEmpty) await tester.tap(signIn);
        await wait(4);
        await home();
        if (!await ask('record', seconds: 120)) throw StateError('запись не началась');
        say('Stowa — what each permission is for');
        await wait(3);
        say('1 · Signed in with the review account from the notes · Stowa Sync brings the demo notes');
        for (var tick = 0; tick < 60 && find.byType(NoteCard).evaluate().isEmpty; tick++) {
          await wait(1);
        }
        if (find.byType(NoteCard).evaluate().isEmpty) throw StateError('заметки не пришли');
        await wait(3);
      });

      // без входа нет заметок — дальше снимать нечего
      if (lines.last.startsWith('FAIL')) return;

      // заметка с напоминанием: по её названию прогон после маршрута узнаёт уведомление
      await step('место', () async {
        say('2 · Location “While Using”: asked when you tap “Remind me here” on a note');
        final reminded = tester.widget<NoteCard>(find.byType(NoteCard).first).item.title;
        File('${folder.path}/reminded.txt').writeAsStringSync(reminded);
        await tester.tap(find.byType(NoteCard).first);
        await wait();
        await tester.tap(find.byTooltip(l.itemRemind).first);
        await wait();
        await tester.tap(find.text(l.placeRemindHere));
        // каждое окно разрешения держим в кадре, пока прогон его не нажмёт
        await wait(3);
        await whenFree(alert: 'location');
        say('3 · Notifications: asked once the first reminder is set');
        await wait(3);
        await whenFree();
        await wait(1);
        say('4 · Location “Always”: Stowa explains first, then iOS asks — reminders fire with the app closed');
        final allow = find.text(l.placesPermissionAllow);
        for (var tick = 0; tick < 12 && allow.evaluate().isEmpty; tick++) {
          await wait(1);
        }
        // «Allow» плашки прогон мог нажать и сам (подпись та же, что у системных окон) — так же годится
        if (allow.evaluate().isEmpty) throw StateError('нет плашки «всегда»');
        await wait(2);
        if (allow.evaluate().isNotEmpty) await tester.tap(allow.last);
        await wait(3);
        await whenFree(alert: 'always');
        await wait(2);
      });

      // напоминание у места при закрытом приложении снимает прогон после маршрута, отдельной
      // частью ролика: свёрнутое приложение iOS замораживает, и маршрут вести его не может

      await step('голос', () async {
        await home();
        say('5 · Microphone: asked when you record a voice note');
        await tester.tap(find.byType(SendButton).last);
        await wait(3);
        await whenFree(alert: 'microphone');
        // запись идёт — несколько секунд голоса и «стоп»
        await wait(4);
        await tester.tap(find.byType(SendButton).last);
        await wait(3);
      });

      await step('фото', () async {
        await home();
        say('6 · Photos: the + tray shows recent photos to attach (asked on first open)');
        await tester.tap(find.byTooltip(l.composerAttach).first);
        await wait(3);
        await whenFree(alert: 'photos');
        await wait(4);
        await tester.binding.handlePopRoute();
        await wait(2);
      });

      // покупки в ролике нет: у учётки проверяющего подписка выдана, экран показал бы «Given by
      // the Stowa team» без кнопок покупки — покупку проверяющий проверяет сам в песочнице (заметки)

      await step('удаление аккаунта', () async {
        await home();
        say('7 · Delete account: Settings → account → Delete account (not confirmed here, to keep the review account)');
        await tapUntil(find.byTooltip(l.settingsTitle), find.byKey(const ValueKey('settings-account')));
        await tapUntil(find.byKey(const ValueKey('settings-account')), find.byKey(const ValueKey('account-delete')));
        await tester.scrollUntilVisible(find.byKey(const ValueKey('account-delete')), 200, scrollable: find.byType(Scrollable).first);
        await wait(4);
      });

      // последняя страница — та заметка: после маршрута прогон свернёт приложение, и
      // напоминание у неё придёт при закрытом приложении
      await home();
      say('Next: the place reminder with the app closed');
      await wait(3);
      caption.value = '';
      await wait(1);
    } catch (error) {
      lines.add('FAIL запуск: ${'$error'.split('\n').first}');
    } finally {
      entry?.remove();
      finish();
    }
    // приложение живо, пока прогон снимает напоминание при закрытом приложении: закончись тест,
    // нажатие уведомления запустило бы маршрут заново. Прогон уберёт «hold» сам
    await ask('hold', seconds: 900);
  });
}
