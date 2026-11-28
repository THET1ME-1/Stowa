/// Ключ ссылки: одноразовый AES-256 для шифрования пакета и blob-ов.
/// Ключ живёт только во фрагменте URL — сервер его не видит.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

final _aes = AesGcm.with256bits();

class ShareKey {
  ShareKey(List<int> bytes) : bytes = Uint8List.fromList(bytes), _secret = SecretKey(bytes) {
    if (bytes.length != 32) throw ArgumentError('ключ ссылки — 32 байта');
  }

  factory ShareKey.generate() {
    final rng = Random.secure();
    return ShareKey(Uint8List.fromList([for (var i = 0; i < 32; i++) rng.nextInt(256)]));
  }

  factory ShareKey.fromBase64Url(String encoded) =>
      ShareKey(base64Url.decode(base64Url.normalize(encoded)));

  final Uint8List bytes;
  final SecretKey _secret;

  String toBase64Url() => base64Url.encode(bytes).replaceAll('=', '');

  /// Зашифровать текст.
  Future<String> seal(String plain) async =>
      base64.encode(await _sealBytes(utf8.encode(plain)));

  /// Расшифровать текст.
  Future<String> open(String sealed) async =>
      utf8.decode(await _openBytes(base64.decode(sealed)));

  /// Зашифровать байты (blob).
  Future<Uint8List> sealBytes(List<int> plain) async =>
      Uint8List.fromList(await _sealBytes(plain));

  /// Расшифровать байты (blob).
  Future<Uint8List> openBytes(List<int> box) async =>
      Uint8List.fromList(await _openBytes(box));

  // nonce | шифр | mac
  Future<List<int>> _sealBytes(List<int> plain) async {
    final box = await _aes.encrypt(plain, secretKey: _secret);
    return box.concatenation();
  }

  Future<List<int>> _openBytes(List<int> data) async {
    final box = SecretBox.fromConcatenation(
      data,
      nonceLength: _aes.nonceLength,
      macLength: _aes.macAlgorithm.macLength,
      copy: false,
    );
    return await _aes.decrypt(box, secretKey: _secret);
  }
}
