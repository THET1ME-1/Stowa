import 'package:flutter/services.dart';

/// Где сейчас лежит секрет.
enum SecretPlace {
  /// В своём хранилище (или стёрт в нём: тогда [StowaSecrets.read] вернёт null).
  own,

  /// Ещё в хранилище `flutter_secure_storage`, где он лежал до 22.12.2026.
  legacy,
  none,
}

/// Секрет записан, а расшифровать его нечем: Android потерял ключ. [cause] — вид сбоя.
class SecretLost implements Exception {
  const SecretLost(this.cause);

  final String cause;

  @override
  String toString() => 'SecretLost($cause)';
}

/// Защищённое хранилище Android. Зачем своё, а не `flutter_secure_storage`: у Stowa в одном
/// процессе несколько движков Flutter (главное окно, полка «Под рукой», фон), а плагин заводит
/// хранилище каждому и между собой их не запирает. Здесь хранилище одно на процесс.
class StowaSecrets {
  const StowaSecrets();

  static const _channel = MethodChannel('stowa/secrets');

  Future<SecretPlace> where(String name) async => SecretPlace.values.byName((await _channel.invokeMethod<String>('where', {'name': name}))!);

  /// null — секрета нет. Записан, но ключа к нему больше нет — [SecretLost]; хранилище не
  /// ответило — [PlatformException]. Чтение никогда ничего не стирает.
  Future<String?> read(String name) async {
    try {
      return await _channel.invokeMethod('read', {'name': name});
    } on PlatformException catch (error) {
      if (error.code == 'lost') throw SecretLost(error.message ?? '');
      rethrow;
    }
  }

  /// Записать; null — стереть. Возвращается, когда запись на диске.
  Future<void> write(String name, String? value) => _channel.invokeMethod('write', {'name': name, 'value': value});

  /// Забрать секрет из прежнего хранилища. Записанное за это время другим движком не затирается:
  /// возвращается то, что лежит в итоге.
  Future<String?> adopt(String name, String value) => _channel.invokeMethod('adopt', {'name': name, 'value': value});
}
