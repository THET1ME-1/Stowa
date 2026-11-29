/// Ответы сервера для «По ссылке»: пакет и meta — JSON с base64, файлы — сырые байты.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'sync_http.dart';

/// Сколько ссылок держит аккаунт; столько же проверяет сервер (stowa-sync, `max_shares`).
const shareLimit = 10;

/// Сроки ссылки в днях; те же принимает сервер (`share_days`). По умолчанию — неделя.
const shareDays = [1, 7, 30];
const shareDefaultDays = 7;

/// Ссылка, как её знает сервер: meta — путь и ключ под ключом хранилища.
class ShareInfo {
  const ShareInfo({required this.id, required this.createdAt, required this.updatedAt, required this.expiresAt, required this.views, required this.size, required this.meta, required this.blobs});

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// После этого ссылка не открывается, а уборка сервера её стирает.
  final DateTime expiresAt;
  final int views;
  final int size;
  final Uint8List meta;
  final Set<String> blobs;

  ShareInfo withExpiry(DateTime expiresAt) =>
      ShareInfo(id: id, createdAt: createdAt, updatedAt: updatedAt, expiresAt: expiresAt, views: views, size: size, meta: meta, blobs: blobs);

  factory ShareInfo.fromJson(Map<String, Object?> json) => ShareInfo(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
    expiresAt: DateTime.parse(json['expires_at'] as String).toLocal(),
    views: json['views'] as int,
    size: json['size'] as int,
    meta: base64.decode(json['meta'] as String),
    blobs: {for (final hash in json['blobs'] as List) hash as String},
  );
}

/// Почему сервер не принял: у каждой причины своя строка на экране.
enum ShareFailure { noSubscription, limit, tooLarge, signedOut, offline, server }

class ShareError implements Exception {
  const ShareError(this.failure);

  final ShareFailure failure;

  @override
  String toString() => 'ShareError(${failure.name})';
}

class ShareApi {
  ShareApi(this._client, this._token, {this.base = syncServer});

  final http.Client _client;
  final String _token;
  final String base;

  static const _timeout = Duration(seconds: 90);

  Map<String, String> get _auth => {'authorization': 'Bearer $_token'};

  Future<http.Response> _send(Future<http.Response> request) async {
    try {
      return await request.timeout(_timeout);
    } catch (_) {
      throw const ShareError(ShareFailure.offline);
    }
  }

  Never _fail(http.Response response) => throw ShareError(switch (response.statusCode) {
    401 => ShareFailure.signedOut,
    402 => ShareFailure.noSubscription,
    409 => ShareFailure.limit,
    413 => ShareFailure.tooLarge,
    _ => ShareFailure.server,
  });

  String _body(Uint8List bundle, Uint8List meta, {List<String>? keep, int? days}) =>
      jsonEncode({'bundle': base64.encode(bundle), 'meta': base64.encode(meta), 'keep': ?keep, 'days': ?days});

  /// Завести ссылку на [days] дней; отдаёт её номер и конец срока.
  Future<(String, DateTime)> create(Uint8List bundle, Uint8List meta, int days) async {
    final response = await _send(_client.post(Uri.parse('$base/v1/shares'), headers: {..._auth, 'content-type': 'application/json'}, body: _body(bundle, meta, days: days)));
    if (response.statusCode != 201) _fail(response);
    final json = jsonDecode(response.body) as Map;
    return (json['id'] as String, DateTime.parse(json['expires_at'] as String).toLocal());
  }

  /// Продлить на [days] дней от сегодня; отдаёт новый конец срока.
  Future<DateTime> term(String id, int days) async {
    final response = await _send(_client.post(Uri.parse('$base/v1/shares/$id/term'), headers: {..._auth, 'content-type': 'application/json'}, body: jsonEncode({'days': days})));
    if (response.statusCode != 200) _fail(response);
    return DateTime.parse((jsonDecode(response.body) as Map)['expires_at'] as String).toLocal();
  }

  /// Файл ссылки; имя — sha256 зашифрованных байтов.
  Future<void> putBlob(String id, String hash, Uint8List data) async {
    final response = await _send(_client.put(Uri.parse('$base/v1/shares/$id/blob/$hash'), headers: {..._auth, 'content-type': 'application/octet-stream'}, body: data));
    if (response.statusCode != 204) _fail(response);
  }

  /// Новый пакет; файлы не из [keep] сервер стирает. Отдаёт файлы из [keep], которых у него нет.
  Future<List<String>> update(String id, Uint8List bundle, Uint8List meta, List<String> keep) async {
    final response = await _send(_client.patch(Uri.parse('$base/v1/shares/$id'), headers: {..._auth, 'content-type': 'application/json'}, body: _body(bundle, meta, keep: keep)));
    if (response.statusCode == 204) return const [];
    if (response.statusCode == 409) {
      final json = jsonDecode(response.body) as Map;
      if (json['error'] == 'missing_blobs') return [for (final hash in json['missing'] as List) hash as String];
    }
    _fail(response);
  }

  Future<List<ShareInfo>> list() async {
    final response = await _send(_client.get(Uri.parse('$base/v1/shares'), headers: _auth));
    if (response.statusCode != 200) _fail(response);
    final json = jsonDecode(response.body) as Map;
    return [for (final share in json['shares'] as List) ShareInfo.fromJson(share as Map<String, Object?>)];
  }

  /// Снять ссылку; уже снятая — тоже успех.
  Future<void> delete(String id) async {
    final response = await _send(_client.delete(Uri.parse('$base/v1/shares/$id'), headers: _auth));
    if (response.statusCode != 204 && response.statusCode != 404) _fail(response);
  }
}
