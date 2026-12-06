import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/api_config.dart';

class ApiClient {
  const ApiClient({
    required this.baseUri,
    this.testUserId,
    this.timeout = const Duration(seconds: 15),
  });

  factory ApiClient.fromConfig() {
    final baseUri = ApiConfig.baseUri;
    if (baseUri == null) {
      throw StateError('API_BASE_URL을 설정해 주세요.');
    }
    return ApiClient(baseUri: baseUri, testUserId: ApiConfig.testUserId);
  }

  final Uri baseUri;
  final String? testUserId;
  final Duration timeout;

  Future<Object?> getJson(
    List<String> pathSegments, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = baseUri.replace(
      pathSegments: [
        ...baseUri.pathSegments.where((segment) => segment.isNotEmpty),
        ...pathSegments,
      ],
      queryParameters: queryParameters,
    );
    final client = HttpClient();
    try {
      return await _get(client, uri).timeout(timeout);
    } on TimeoutException {
      throw const ApiException('서버 응답이 지연되고 있어요. 다시 시도해 주세요.');
    } on IOException {
      throw const ApiException('서버에 연결할 수 없어요. 연결 상태를 확인해 주세요.');
    } on FormatException {
      throw const ApiException('서버 응답을 읽을 수 없어요.');
    } finally {
      client.close(force: true);
    }
  }

  Future<Object?> _get(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final userId = testUserId;
    if (userId != null) {
      request.headers.set('X-User-Id', userId);
    }

    final response = await request.close();
    final statusCode = response.statusCode;
    final body = await response.transform(utf8.decoder).join();
    if (statusCode < 200 || statusCode >= 300) {
      throw _readError(statusCode, body);
    }
    return body.trim().isEmpty ? null : jsonDecode(body);
  }

  ApiException _readError(int statusCode, String body) {
    try {
      final json = jsonDecode(body);
      if (json case {'error': final Map error}) {
        final message = error['message'];
        if (message is String && message.trim().isNotEmpty) {
          final code = error['code'];
          return ApiException(
            message,
            statusCode: statusCode,
            code: code is String ? code : null,
          );
        }
      }
    } on FormatException {
      // Some server errors return plain text or HTML.
    }
    return ApiException('요청을 처리할 수 없어요.', statusCode: statusCode);
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;
}
