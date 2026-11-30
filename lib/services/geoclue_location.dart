import 'dart:async';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Место на компьютере с Linux: системная служба GeoClue по D-Bus (Wi-Fi рядом, IP, GPS,
/// если он есть). Ставится вместо отсутствующей Linux-части `geolocator` при запуске, и все
/// вызовы `Geolocator` приложения — «Я здесь», «рядом» в поиске, место заметки — идут сюда.
///
/// Готовый `geolocator_linux` не подходит: он на `dbus` 0.7, а `connectivity_plus` требует 0.8.
class GeoClueGeolocator extends GeolocatorPlatform {
  DBusClient? _system;
  Position? _last;

  static const _service = 'org.freedesktop.GeoClue2';
  static const _clientInterface = 'org.freedesktop.GeoClue2.Client';
  static const _locationInterface = 'org.freedesktop.GeoClue2.Location';

  DBusClient get _bus => _system ??= DBusClient.system();

  /// Ставит эту реализацию вместо Linux-части, которой у `geolocator` нет.
  static void register() => GeolocatorPlatform.instance = GeoClueGeolocator();

  /// У приложения вне песочницы GeoClue разрешения не спрашивает — отдаёт место всякому, если
  /// в системе включены службы местоположения. Тогда Stowa молча ставила бы место каждой
  /// заметке. Поэтому разрешение, как на телефоне, даёт сам человек первым действием с местом
  /// («Я сейчас здесь», выключатель «Запоминать, где сохранено»), и оно запоминается.
  static const _allowedKey = 'geoclue_allowed';

  // тот же экземпляр настроек, что у всего приложения: на Linux они лежат одним файлом, и
  // второй способ записи затирал бы ключи первого своим кэшем
  @override
  Future<LocationPermission> checkPermission() async =>
      ((await SharedPreferences.getInstance()).getBool(_allowedKey) ?? false) ? LocationPermission.whileInUse : LocationPermission.denied;

  @override
  Future<LocationPermission> requestPermission() async {
    await (await SharedPreferences.getInstance()).setBool(_allowedKey, true);
    return LocationPermission.whileInUse;
  }

  /// Служба есть и место в системе не выключено. В GNOME выключатель — ключ
  /// `org.gnome.system.location enabled`: при выключенном GeoClue отказывает всем.
  @override
  Future<bool> isLocationServiceEnabled() async {
    if (!await _hasService()) return false;
    try {
      final result = await Process.run('gsettings', ['get', 'org.gnome.system.location', 'enabled']);
      if (result.exitCode == 0) return (result.stdout as String).trim() == 'true';
    } on ProcessException {
      // не GNOME: выключателя нет, решает сама служба
    }
    return true;
  }

  Future<bool> _hasService() async {
    try {
      final names = await _bus.listActivatableNames();
      return names.contains(_service) || (await _bus.listNames()).contains(_service);
    } on Object {
      return false;
    }
  }

  /// Последнее место этого запуска: у GeoClue своего кэша для приложения нет.
  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) async => _last;

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) async {
    final accuracy = locationSettings?.accuracy ?? LocationAccuracy.best;
    final limit = locationSettings?.timeLimit ?? const Duration(seconds: 20);
    final manager = DBusRemoteObject(_bus, name: _service, path: DBusObjectPath('/org/freedesktop/GeoClue2/Manager'));
    final DBusRemoteObject client;
    try {
      final reply = await manager.callMethod('org.freedesktop.GeoClue2.Manager', 'GetClient', [], replySignature: DBusSignature('o'));
      client = DBusRemoteObject(_bus, name: _service, path: reply.values.first.asObjectPath());
    } on DBusMethodResponseException {
      throw const LocationServiceDisabledException();
    }
    // имя приложения для агента GeoClue: по нему он решает, давать ли место (app.stowa.desktop)
    await client.setProperty(_clientInterface, 'DesktopId', const DBusString('app.stowa'));
    await client.setProperty(_clientInterface, 'RequestedAccuracyLevel', DBusUint32(_level(accuracy)));
    final updated = DBusRemoteObjectSignalStream(object: client, interface: _clientInterface, name: 'LocationUpdated', signature: DBusSignature('oo'));
    final first = updated.first;
    try {
      await client.callMethod(_clientInterface, 'Start', [], replySignature: DBusSignature(''));
    } on DBusMethodResponseException {
      // выключено в системе или агент не разрешил
      throw const PermissionDeniedException('GeoClue отказал');
    }
    try {
      final signal = await first.timeout(limit);
      final position = await _read(signal.values[1].asObjectPath());
      _last = position;
      return position;
    } on TimeoutException {
      throw TimeoutException('GeoClue не ответил', limit);
    } finally {
      await client.callMethod(_clientInterface, 'Stop', [], replySignature: DBusSignature('')).catchError((Object _) => DBusMethodSuccessResponse());
    }
  }

  Future<Position> _read(DBusObjectPath path) async {
    final location = DBusRemoteObject(_bus, name: _service, path: path);
    final values = await location.getAllProperties(_locationInterface);
    double number(String key) => values[key]?.asDouble() ?? 0;
    // Timestamp — (секунды, микросекунды) от начала эпохи
    final stamp = values['Timestamp']?.asStruct();
    final timestamp = stamp == null
        ? DateTime.now()
        : DateTime.fromMicrosecondsSinceEpoch(stamp[0].asUint64() * 1000000 + stamp[1].asUint64());
    final altitude = number('Altitude');
    // GeoClue отдаёт -1 и -1.7976931348623157e+308, когда величины нет
    bool known(double value) => value > -1e300 && value >= 0;
    return Position(
      latitude: number('Latitude'),
      longitude: number('Longitude'),
      timestamp: timestamp,
      accuracy: number('Accuracy'),
      altitude: altitude > -1e300 ? altitude : 0,
      altitudeAccuracy: 0,
      heading: known(number('Heading')) ? number('Heading') : 0,
      headingAccuracy: 0,
      speed: known(number('Speed')) ? number('Speed') : 0,
      speedAccuracy: 0,
    );
  }

  /// Точность geolocator → уровень GeoClue: город (4), улица (6), точно (8).
  static int _level(LocationAccuracy accuracy) => switch (accuracy) {
    LocationAccuracy.lowest || LocationAccuracy.low || LocationAccuracy.reduced => 4,
    LocationAccuracy.medium => 6,
    _ => 8,
  };
}
