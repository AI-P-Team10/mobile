import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/core/network/api_client.dart';
import 'package:safety_report/features/auth/profile_api.dart';

void main() {
  test('loads the account and sends only the edited phone in PATCH', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final api = ProfileApi(
      ApiClient(
        baseUri: Uri.parse('http://127.0.0.1:${server.port}/api/v1'),
        accessToken: 'test-token',
      ),
    );
    final requests =
        <({String method, String path, String? auth, String body})>[];
    server.listen((request) async {
      final body = await request
          .cast<List<int>>()
          .transform(utf8.decoder)
          .join();
      requests.add((
        method: request.method,
        path: request.uri.path,
        auth: request.headers.value(HttpHeaders.authorizationHeader),
        body: body,
      ));
      request.response
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'name': '김현장',
            'role': 'worker',
            'team': null,
            'site': 'A 사업장',
            'phone': body.isEmpty ? null : '010-1234-5678',
          }),
        );
      await request.response.close();
    });

    final profile = await api.fetch();
    expect(profile.name, '김현장');
    expect(profile.team, isNull);
    expect(profile.phone, isNull);

    final updated = await api.savePhone('010-1234-5678');
    expect(updated.phone, '010-1234-5678');
    expect(requests.map((request) => request.method), ['GET', 'PATCH']);
    expect(requests.map((request) => request.path), [
      '/api/v1/me',
      '/api/v1/me',
    ]);
    expect(requests.last.auth, 'Bearer test-token');
    expect(jsonDecode(requests.last.body), {'phone': '010-1234-5678'});
  });
}
