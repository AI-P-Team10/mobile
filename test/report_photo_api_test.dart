import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/core/network/api_client.dart';
import 'package:safety_report/features/reports/report_photo_api.dart';

void main() {
  test(
    'uploads a multipart photo with the session token and reads its ID',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final api = ReportPhotoApi(
        ApiClient(
          baseUri: Uri.parse('http://127.0.0.1:${server.port}/api/v1'),
          accessToken: 'test-token',
        ),
      );

      Future<void> respond() async {
        final request = await server.first;
        final body = await request
            .cast<List<int>>()
            .transform(latin1.decoder)
            .join();
        request.response
          ..statusCode = HttpStatus.created
          ..headers.contentType = ContentType.json
          ..write('{"id":12}');
        await request.response.close();

        expect(request.method, 'POST');
        expect(request.uri.path, '/api/v1/files');
        expect(
          request.headers.value(HttpHeaders.authorizationHeader),
          'Bearer test-token',
        );
        final contentType = request.headers.contentType!;
        expect(contentType.mimeType, 'multipart/form-data');
        expect(body, contains('--${contentType.parameters['boundary']}'));
        expect(body, contains('name="file"; filename="report.png"'));
        expect(body, contains(latin1.decode([137, 80, 78, 71])));
      }

      await Future.wait([
        respond(),
        expectLater(
          api.upload([137, 80, 78, 71], filename: 'report.png'),
          completion(12),
        ),
      ]);
    },
  );
}
