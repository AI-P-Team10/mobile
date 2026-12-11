import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/core/network/api_client.dart';
import 'package:safety_report/features/auth/auth_api.dart';

void main() {
  test(
    'refreshes after a 401 and retries the original JSON request once',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final baseUri = Uri.parse('http://127.0.0.1:${server.port}/api/v1');
      final requests = <({String path, String? bearer, String body})>[];
      server.listen((request) async {
        final body = await request
            .cast<List<int>>()
            .transform(utf8.decoder)
            .join();
        final bearer = request.headers.value(HttpHeaders.authorizationHeader);
        final path = request.uri.path;
        requests.add((path: path, bearer: bearer, body: body));
        if (path == '/api/v1/auth/refresh') {
          request.response.write(
            jsonEncode({'token': 'new-access', 'refresh_token': 'new-refresh'}),
          );
        } else {
          request.response.statusCode = HttpStatus.unauthorized;
        }
        await request.response.close();
      });

      String? refreshToken;
      final api = ApiClient(
        baseUri: baseUri,
        accessToken: 'old-access',
        refreshAccessToken: (_) async {
          final tokens = await AuthApi(ApiClient(baseUri: baseUri))
              .refresh('old-refresh');
          refreshToken = tokens.refreshToken;
          return tokens.accessToken;
        },
      );

      await expectLater(
        api.postJson(['reports'], {'location': 'A동'}),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            401,
          ),
        ),
      );
      expect(refreshToken, 'new-refresh');
      expect(requests, [
        (
          path: '/api/v1/reports',
          bearer: 'Bearer old-access',
          body: jsonEncode({'location': 'A동'}),
        ),
        (
          path: '/api/v1/auth/refresh',
          bearer: null,
          body: jsonEncode({'refresh_token': 'old-refresh'}),
        ),
        (
          path: '/api/v1/reports',
          bearer: 'Bearer new-access',
          body: jsonEncode({'location': 'A동'}),
        ),
      ]);
    },
  );
}
