import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/audio/voice_playback.dart';
import 'package:stowa/core/system_tools.dart';

// Проигрыватель компьютера на настоящем ffmpeg: запись телефона (.m4a, AAC) и сайта (.webm,
// Opus). Вместо pacat — сценарий, который пишет звук в файл: колонки тесту не нужны.
void main() {
  final ffmpeg = systemTool('ffmpeg');
  final ffprobe = systemTool('ffprobe');
  late Directory folder;
  late File heard;
  late String? Function(String) tools;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('voice');
    heard = File('${folder.path}/heard.raw');
    // как настоящий: берёт звук со скоростью звука — 0,1 с стерео 16 бит 48 кГц за 0,1 с
    final pacat = File('${folder.path}/pacat')
      ..writeAsStringSync(
        '#!/usr/bin/env python3\nimport sys, time\n'
        'with open("${heard.path}", "wb") as out:\n'
        '    while chunk := sys.stdin.buffer.read(19200):\n'
        '        out.write(chunk); out.flush(); time.sleep(0.1)\n',
      );
    await Process.run('chmod', ['+x', pacat.path]);
    tools = (name) => name == 'pacat' ? pacat.path : systemTool(name);
  });
  tearDown(() => folder.delete(recursive: true));

  Future<String> sample(String name, List<String> codec) async {
    final path = '${folder.path}/$name';
    final made = await Process.run(ffmpeg!, ['-v', 'error', '-f', 'lavfi', '-i', 'sine=frequency=440:duration=1.2', ...codec, path]);
    expect(made.exitCode, 0, reason: '${made.stderr}');
    return path;
  }

  for (final (name, codec) in [
    ('phone.m4a', ['-c:a', 'aac']),
    ('site.webm', ['-c:a', 'libopus']),
  ]) {
    test('$name: длина, звук до конца и «доиграла» сама', () async {
      if (ffmpeg == null || ffprobe == null) return markTestSkipped('нет ffmpeg');
      final player = ProcessVoicePlayback(tool: tools);
      addTearDown(player.dispose);
      final length = await player.open(await sample(name, codec));
      expect(length!.inMilliseconds, closeTo(1200, 120));
      final states = <bool>[];
      final ended = Completer<void>();
      player.playing.listen((playing) {
        states.add(playing);
        if (!playing && !ended.isCompleted) ended.complete();
      });
      await player.play();
      await ended.future.timeout(const Duration(seconds: 10));
      expect(states, [true, false]);
      // 1,2 с стерео 16 бит 48 кГц ≈ 230 КБ
      expect(heard.lengthSync(), closeTo(1.2 * 48000 * 4, 48000 * 4 * 0.15));
    });
  }

  test('пауза держит место, скорость 2× укорачивает звук вдвое', () async {
    if (ffmpeg == null || ffprobe == null) return markTestSkipped('нет ffmpeg');
    final player = ProcessVoicePlayback(tool: tools);
    addTearDown(player.dispose);
    await player.open(await sample('long.m4a', ['-c:a', 'aac']));
    final positions = <Duration>[];
    player.position.listen(positions.add);
    await player.play();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await player.pause();
    final paused = positions.last;
    expect(paused.inMilliseconds, inInclusiveRange(250, 600));
    await player.seek(Duration.zero);
    await player.setSpeed(2);
    final ended = player.playing.firstWhere((playing) => !playing);
    await player.play();
    await ended.timeout(const Duration(seconds: 10));
    expect(heard.lengthSync(), closeTo(0.6 * 48000 * 4, 48000 * 4 * 0.15));
  });

  test('без ffmpeg запись не открывается: null, а не падение', () async {
    final player = ProcessVoicePlayback(tool: (_) => null);
    addTearDown(player.dispose);
    expect(await player.open('/нет/такого.m4a'), isNull);
  });
}
