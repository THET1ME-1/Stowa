import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stowa/core/system_tools.dart';
import 'package:stowa/services/media_probe_ffmpeg.dart';

void main() {
  test('ответ ffprobe: длина и размер, вертикальный ролик телефона — выше, чем шире', () {
    const landscape = '{"streams":[{"width":1920,"height":1080}],"format":{"duration":"12.480000"}}';
    final wide = videoInfoFromProbe(landscape)!;
    expect(wide.length, const Duration(milliseconds: 12480));
    expect((wide.width, wide.height), (1920, 1080));

    // новый ffprobe пишет поворот в side_data, старый — в теге rotate
    const sideData = '{"streams":[{"width":1920,"height":1080,"side_data_list":[{"rotation":-90}]}],"format":{"duration":"3.0"}}';
    expect((videoInfoFromProbe(sideData)!.width, videoInfoFromProbe(sideData)!.height), (1080, 1920));
    const tag = '{"streams":[{"width":1920,"height":1080,"tags":{"rotate":"90"}}],"format":{"duration":"3.0"}}';
    expect(videoInfoFromProbe(tag)!.height, 1920);
  });

  test('без длины или не JSON — null', () {
    expect(videoInfoFromProbe('{"streams":[],"format":{}}'), isNull);
    expect(videoInfoFromProbe('не json'), isNull);
  });

  // настоящий ffmpeg, если он есть на машине: длина и кадр из ролика с часами
  test('настоящий ролик: длина, размер и кадр', () async {
    final ffmpeg = systemTool('ffmpeg');
    if (ffmpeg == null || systemTool('ffprobe') == null) return markTestSkipped('нет ffmpeg');
    final folder = await Directory.systemTemp.createTemp('probe');
    addTearDown(() => folder.delete(recursive: true));
    final video = '${folder.path}/clip.mp4';
    final made = await Process.run(ffmpeg, ['-v', 'error', '-f', 'lavfi', '-i', 'testsrc=size=640x360:rate=10:duration=2', '-pix_fmt', 'yuv420p', video]);
    expect(made.exitCode, 0);
    const probe = FfmpegMediaProbe();
    final info = (await probe.probe(video))!;
    expect(info.length.inMilliseconds, closeTo(2000, 150));
    expect((info.width, info.height), (640, 360));
    // кадры заметки ложатся в её папку, которой ещё нет
    final frame = '${folder.path}/.stowa/frames/note/0.jpg';
    expect(await probe.frames(video, [const Duration(milliseconds: 500)], [frame], maxSide: 320), [true]);
    expect(File(frame).lengthSync(), greaterThan(0));
  });
}
