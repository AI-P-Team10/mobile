import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/features/auth/auth_session_store.dart';
import 'package:safety_report/features/auth/auth_tokens.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  final store = AuthSessionStore(Uri.parse('https://example.test/api/v1'));

  String tokenExpiringAt(DateTime date) {
    final claims = {'exp': date.millisecondsSinceEpoch ~/ 1000};
    final payload = base64Url.encode(utf8.encode(jsonEncode(claims)));
    return 'header.$payload.signature';
  }

  test(
    'restores the token pair for its server even after access expires',
    () async {
      final token = tokenExpiringAt(
        DateTime.now().subtract(const Duration(minutes: 1)),
      );
      await store.save(AuthTokens(token, 'refresh-token'));

      final restored = await store.restore();
      expect(restored?.accessToken, token);
      expect(restored?.refreshToken, 'refresh-token');
      final otherServer = AuthSessionStore(
        Uri.parse('https://other.test/api/v1'),
      );
      expect(await otherServer.restore(), isNull);

      await store.clear();
      expect(await store.restore(), isNull);
    },
  );

  test('clears expired or malformed tokens during restoration', () async {
    for (final token in [
      tokenExpiringAt(DateTime.now().subtract(const Duration(minutes: 1))),
      'invalid-token',
    ]) {
      await const FlutterSecureStorage().write(
        key: 'worker_access_token:https://example.test/api/v1',
        value: token,
      );
      expect(await store.restore(), isNull);
      expect(await const FlutterSecureStorage().readAll(), isEmpty);
    }
  });
}
