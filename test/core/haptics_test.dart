import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/haptics.dart';
import 'package:stowa/core/widgets/undo_snack.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  // что ушло в свой канал вибрации и в системный
  late List<List<Map<Object?, Object?>>> played;
  late List<String?> system;

  void listen({bool nativeReady = true}) {
    played = [];
    system = [];
    messenger.setMockMethodCallHandler(Haptics.channel, nativeReady
        ? (call) async {
            if (call.method == 'play') played.add([for (final step in call.arguments as List) step as Map]);
            return null;
          }
        : null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') system.add(call.arguments as String?);
      return null;
    });
  }

  tearDown(() {
    messenger.setMockMethodCallHandler(Haptics.channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('удаление в корзину — три импульса, каждый слабее прошлого', () async {
    listen();
    await Haptics.delete();
    expect(played, hasLength(1));
    final steps = played.single;
    expect(steps, hasLength(3));
    final strengths = [for (final step in steps) step['strength'] as double];
    expect(strengths[0], greaterThan(strengths[1]));
    expect(strengths[1], greaterThan(strengths[2]));
    final starts = [for (final step in steps) step['at'] as int];
    expect(starts.first, 0);
    expect(starts[1], greaterThan(starts[0]));
    expect(starts[2], greaterThan(starts[1]));
  });

  test('у каждого действия свой узор', () async {
    listen();
    final effects = <String, Future<void> Function()>{
      'send': Haptics.send,
      'delete': Haptics.delete,
      'purge': Haptics.purge,
      'restore': Haptics.restore,
      'pin': () => Haptics.pin(true),
      'unpin': () => Haptics.pin(false),
      'move': Haptics.move,
      'recordStart': Haptics.recordStart,
      'error': Haptics.error,
    };
    for (final effect in effects.values) {
      await effect();
    }
    expect(played, hasLength(effects.length));
    final shapes = {for (final steps in played) steps.toString()};
    expect(shapes, hasLength(effects.length), reason: 'два действия вибрируют одинаково');
  });

  test('силы от 0 до 1, первый импульс сразу, остальные по порядку', () async {
    listen();
    for (final pattern in HapticPattern.all) {
      expect(pattern.steps.first.at, 0, reason: pattern.name);
      for (var index = 0; index < pattern.steps.length; index++) {
        final step = pattern.steps[index];
        expect(step.strength, inInclusiveRange(0.1, 1.0), reason: pattern.name);
        if (index > 0) expect(step.at, greaterThan(pattern.steps[index - 1].at), reason: pattern.name);
      }
    }
  });

  test('канала нет (старая сборка, чужой движок) — системное долгое нажатие', () async {
    listen(nativeReady: false);
    await Haptics.delete();
    expect(played, isEmpty);
    expect(system, [null]);
  });

  test('долгое нажатие остаётся системным, без своего канала', () async {
    listen();
    await Haptics.longPress();
    expect(played, isEmpty);
    expect(system, [null]);
  });

  test('на iPhone узор идёт в тот же канал', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    listen();
    await Haptics.delete();
    expect(played.single, hasLength(3));
  });

  Future<void> snack(WidgetTester tester, {required bool restores}) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showUndo(ScaffoldMessenger.of(context), message: 'Удалено', label: 'Отменить', onUndo: () {}, restores: restores),
            child: const Text('Удалить'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отменить'));
    await tester.pumpAndSettle();
  }

  testWidgets('«Отменить» на плашке — узор возврата', (tester) async {
    listen();
    await snack(tester, restores: true);
    expect(played, hasLength(1));
    expect(played.single.first['kind'], HapticPattern.restore.steps.first.kind.name);
  });

  testWidgets('кнопка плашки, которая ведёт дальше («Открыть»), не вибрирует возвратом', (tester) async {
    listen();
    await snack(tester, restores: false);
    expect(played, isEmpty);
  });

  test('на компьютере тихо', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    listen();
    await Haptics.delete();
    expect(played, isEmpty);
    expect(system, isEmpty);
  });
}
