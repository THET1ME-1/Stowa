import 'dart:convert';
import 'dart:io';

import '../core/system_tools.dart';
import 'media_probe.dart';

/// Свой ролик на компьютере: длину и размер читает `ffprobe`, кадры вынимает `ffmpeg` —
/// программы системы (на Ubuntu — пакет ffmpeg). Нет их — ролик остаётся без кадров и длины,
/// как у телефона без кодека; заметка и файл при этом целы.
class FfmpegMediaProbe implements MediaProbe {
  const FfmpegMediaProbe();

  @override
  Future<VideoInfo?> probe(String path) async {
    final ffprobe = systemTool('ffprobe');
    if (ffprobe == null) return null;
    final result = await Process.run(ffprobe, [
      '-v', 'error',
      '-select_streams', 'v:0',
      '-show_entries', 'format=duration:stream=width,height:stream_side_data=rotation:stream_tags=rotate',
      '-of', 'json',
      path,
    ]);
    if (result.exitCode != 0) return null;
    return videoInfoFromProbe(result.stdout as String);
  }

  @override
  Future<List<bool>> frames(String path, List<Duration> at, List<String> outs, {int maxSide = 720}) async {
    final ffmpeg = systemTool('ffmpeg');
    if (ffmpeg == null) return [for (final _ in at) false];
    final written = <bool>[];
    for (var index = 0; index < at.length; index++) {
      final seconds = (at[index].inMilliseconds / 1000).toStringAsFixed(3);
      // длинная сторона не больше maxSide, другая — пропорционально и чётная; поворот
      // телефонного ролика ffmpeg применяет сам
      final scale = "scale='if(gt(iw,ih),min(iw,$maxSide),-2)':'if(gt(iw,ih),-2,min(ih,$maxSide))'";
      // папки кадров заметки ещё нет: ffmpeg сам её не заводит, как канал Android
      await File(outs[index]).parent.create(recursive: true);
      final result = await Process.run(ffmpeg, ['-v', 'error', '-y', '-ss', seconds, '-i', path, '-frames:v', '1', '-vf', scale, '-q:v', '3', outs[index]]);
      written.add(result.exitCode == 0 && File(outs[index]).existsSync() && File(outs[index]).lengthSync() > 0);
    }
    return written;
  }
}

/// Ответ `ffprobe -of json` — длина и размер, как видит человек: ролик, снятый телефоном
/// вертикально, лежит боком с пометкой поворота на 90°, его ширина и высота меняются местами.
VideoInfo? videoInfoFromProbe(String json) {
  final Map<String, Object?> data;
  try {
    data = jsonDecode(json) as Map<String, Object?>;
  } on FormatException {
    return null;
  }
  final duration = double.tryParse('${(data['format'] as Map?)?['duration'] ?? ''}');
  if (duration == null) return null;
  final streams = data['streams'];
  final stream = streams is List && streams.isNotEmpty && streams.first is Map ? streams.first as Map : const {};
  var width = stream['width'] as int?;
  var height = stream['height'] as int?;
  final sideData = stream['side_data_list'];
  final rotation = [
    if (sideData is List)
      for (final side in sideData)
        if (side is Map && side['rotation'] is num) (side['rotation'] as num).toInt(),
    ?int.tryParse('${(stream['tags'] as Map?)?['rotate'] ?? ''}'),
  ].firstOrNull;
  if (rotation != null && rotation.abs() % 180 == 90) (width, height) = (height, width);
  return VideoInfo(length: Duration(milliseconds: (duration * 1000).round()), width: width, height: height);
}
