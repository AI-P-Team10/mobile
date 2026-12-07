import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/api_config.dart';

class ApiClient {
  const ApiClient({
    required this.baseUri,
    this.accessToken,
    this.onUnauthorized,
    this.timeout = const Duration(seconds: 15),
  });

  factory ApiClient.fromConfig({String? accessToken}) {
    final baseUri = ApiConfig.baseUri;
    if (baseUri == null) {
      throw StateError('API_BASE_URL을 설정해 주세요.');
    }
    return ApiClient(baseUri: baseUri, accessToken: accessToken);
  }

  final Uri baseUri;
  final String? accessToken;
  final void Function()? onUnauthorized;
  final Duration timeout;

  Future<Object?> getJson(
    List<String> pathSegments, {
    Map<String, String>? queryParameters,
  }) => _send('GET', pathSegments, queryParameters: queryParameters);

  Future<Object?> postJson(
    List<String> pathSegments,
    Map<String, Object?> body,
  ) => _send('POST', pathSegments, body: body);

  Future<Object?> _send(
    String method,
    List<String> pathSegments, {
    Map<String, String>? queryParameters,
    Map<String, Object?>? body,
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
      return await _request(client, method, uri, body).timeout(timeout);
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

  Future<Object?> _request(
    HttpClient client,
    String method,
    Uri uri,
    Map<String, Object?>? body,
  ) async {
    final request = await client.openUrl(method, uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final token = accessToken;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonEncode(body)));
    }

    final response = await request.close();
    final statusCode = response.statusCode;
    if (statusCode == HttpStatus.unauthorized && token != null) {
      onUnauthorized?.call();
    }
    final responseBody = await response.transform(utf8.decoder).join();
    if (statusCode < 200 || statusCode >= 300) {
      throw _readError(statusCode, responseBody);
    }
    return responseBody.trim().isEmpty ? null : jsonDecode(responseBody);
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
