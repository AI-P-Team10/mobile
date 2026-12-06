import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSessionStore {
  AuthSessionStore(Uri baseUri) : _key = 'worker_access_token:$baseUri';

  static const _storage = FlutterSecureStorage();
  final String _key;

  Future<void> save(String token) => _storage.write(key: _key, value: token);

  Future<String?> restore() async {
    final token = await _storage.read(key: _key);
    if (token == null) return null;
    if (_isUnexpired(token)) return token;
    await clear();
    return null;
  }

  Future<void> clear() => _storage.delete(key: _key);

  bool _isUnexpired(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      if (claims case {'exp': final int expiresAt}) {
        return expiresAt > DateTime.now().millisecondsSinceEpoch ~/ 1000;
      }
    } on FormatException {
      return false;
    }
    return false;
  }
}
