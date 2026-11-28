/// HTTP-клиент ссылок «По ссылке». Пакет и blob-ы — сырые байты, без multipart.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'sync_http.dart';

class ShareInfo {
  const ShareInfo({required this.id, required this.created_at, required this.views, required this.size});

  final String id;
  final DateTime created_at;
  final int views;
  final int size;

  factory ShareInfo.fromJson(Map<String, Object?> json) => ShareInfo(
    id: json['id'] as String,
    created_at: DateTime.parse(json['created_at'] as String),
    views: json['views'] as int,
    size: json['size'] as int,
  );
}

class ShareApi {
  ShareApi(this._client, this._token, {this.base = syncServer});

  final http.Client _client;
  final String _token;
  final String base;

  static const _timeout = Duration(seconds: 60);

  Map<String, String> get _auth => {'authorization': 'Bearer $_token'};

  /// Создать ссылку. Возвращает share_id.
  Future<String> create(Uint8List bundle) async {
    final response = await _client.post(
      Uri.parse('$base/v1/shares'),
      headers: {..._auth, 'content-type': 'application/octet-stream'},
      body: bundle,
    ).timeout(_timeout);
    if (response.statusCode == 402) throw const SyncHttpError(402);
    if (response.statusCode == 409) throw const SyncHttpError(409, 'limit');
    if (response.statusCode != 201) throw SyncHttpError(response.statusCode, response.body);
    return (jsonDecode(response.body) as Map)['id'] as String;
  }

  /// Загрузить blob.
  Future<void> put_blob(String share_id, String hash, Uint8List data) async {
    final response = await _client.put(
      Uri.parse('$base/v1/shares/$share_id/blob/$hash'),
      headers: {..._auth, 'content-type': 'application/octet-stream'},
      body: data,
    ).timeout(_timeout);
    if (response.statusCode != 204) throw SyncHttpError(response.statusCode, response.body);
  }

  /// Обновить пакет (при правке заметки).
  Future<void> update(String share_id, Uint8List bundle) async {
    final response = await _client.patch(
      Uri.parse('$base/v1/shares/$share_id'),
      headers: {..._auth, 'content-type': 'application/octet-stream'},
      body: bundle,
    ).timeout(_timeout);
    if (response.statusCode != 204) throw SyncHttpError(response.statusCode, response.body);
  }

  /// Список своих ссылок.
  Future<List<ShareInfo>> list() async {
    final response = await _client.get(
      Uri.parse('$base/v1/shares'),
      headers: _auth,
    ).timeout(_timeout);
    if (response.statusCode != 200) throw SyncHttpError(response.statusCode, response.body);
    final json = jsonDecode(response.body) as Map;
    return [for (final s in json['shares'] as List) ShareInfo.fromJson(s as Map<String, Object?>)];
  }

  /// Снять ссылку.
  Future<void> delete(String share_id) async {
    final response = await _client.delete(
      Uri.parse('$base/v1/shares/$share_id'),
      headers: _auth,
    ).timeout(_timeout);
    if (response.statusCode != 204) throw SyncHttpError(response.statusCode, response.body);
  }
}
