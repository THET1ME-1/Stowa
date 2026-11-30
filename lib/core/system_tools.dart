import 'dart:io';

import 'fs/paths.dart' as p;

/// Программа системы по `PATH`: ffmpeg, ffprobe, parecord. Нет — null. На компьютере ими
/// пишется голос и читаются ролики: своих частей для этого у Flutter на Linux нет.
String? systemTool(String name) {
  final path = Platform.environment['PATH'] ?? '';
  for (final folder in path.split(':')) {
    if (folder.isEmpty) continue;
    final candidate = File(p.join(folder, name));
    if (candidate.existsSync()) return candidate.path;
  }
  return null;
}
