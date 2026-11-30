import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'fs/paths.dart' as p;

/// Система компьютера словами: «Ubuntu 25.10», «Fedora Linux 41». Не узнали — «Linux».
Future<({String name, String version})> desktopSystem() async {
  try {
    if (Platform.isLinux) {
      final info = await DeviceInfoPlugin().linuxInfo;
      return (name: info.name, version: info.versionId ?? '');
    }
  } on Object {
    // нет /etc/os-release — редкая сборка системы
  }
  return (name: Platform.operatingSystem == 'linux' ? 'Linux' : Platform.operatingSystem, version: '');
}

/// О компьютере для отчётов об ошибках и обращений — тот же `about.json`, что на Android
/// пишет Kotlin: версия Stowa и система. Имени компьютера и человека здесь нет: в отчёт
/// уходит только то, что его не выдаёт.
Future<Map<String, Object?>> desktopAbout() async {
  final package = await PackageInfo.fromPlatform();
  final system = await desktopSystem();
  return {
    'release': 'app.stowa@${package.version}+${package.buildNumber}',
    'os_name': system.name,
    'os': system.version,
  };
}

/// Положить [about] туда, где его ищут отчёты и экран обращения (`crashes/about.json`).
Future<void> writeDesktopAbout(Directory appSupport, Map<String, Object?> about) async {
  final folder = Directory(p.join(appSupport.path, 'crashes'));
  await folder.create(recursive: true);
  await File(p.join(folder.path, 'about.json')).writeAsString(jsonEncode(about));
}

/// Имя этого компьютера для синхронизации и истории правок: «Ubuntu, alex-laptop» — так
/// видно, с какого из нескольких компьютеров пришла правка. Имя хоста задаёт сам человек.
Future<String> computerName() async {
  final system = await desktopSystem();
  final host = Platform.localHostname;
  return host.isEmpty ? system.name : '${system.name}, $host';
}
