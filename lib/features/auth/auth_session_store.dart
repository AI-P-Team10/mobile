import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_tokens.dart';

class AuthSessionStore {
  AuthSessionStore(Uri baseUri) : _key = 'worker_access_token:$baseUri';

  static const _storage = FlutterSecureStorage();
  final String _key;

  Future<void> save(AuthTokens tokens) => _storage.write(
    key: _key,
    value: jsonEncode({
      'token': tokens.accessToken,
      'refresh_token': tokens.refreshToken,
    }),
  );

  Future<AuthTokens?> restore() async {
    final stored = await _storage.read(key: _key);
    if (stored == null) return null;
    if (stored.startsWith('{')) {
      try {
        if (jsonDecode(stored)
            case {
              'token': final String access,
              'refresh_token': final String? refresh,
            }
            when access.isNotEmpty) {
          if (refresh != null && refresh.isNotEmpty) {
            return AuthTokens(access, refresh);
          }
          if (_isUnexpired(access)) return AuthTokens(access, null);
        }
      } on FormatException {
        // An unreadable session is cleared below.
      }
    } else if (_isUnexpired(stored)) {
      return AuthTokens(stored, null);
    }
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
