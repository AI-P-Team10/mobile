import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiClient {
  const ApiClient({
    required this.baseUri,
    this.accessToken,
    this.currentAccessToken,
    this.refreshAccessToken,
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
  final String? Function()? currentAccessToken;
  final Future<String?> Function(String rejectedToken)? refreshAccessToken;
  final Duration timeout;

  Future<Object?> getJson(
    List<String> pathSegments, {
    Map<String, String>? queryParameters,
  }) => _send('GET', pathSegments, queryParameters: queryParameters);

  Future<Object?> postJson(
    List<String> pathSegments,
    Map<String, Object?> body,
  ) => _sendJson('POST', pathSegments, body);

  Future<Object?> patchJson(
    List<String> pathSegments,
    Map<String, Object?> body,
  ) => _sendJson('PATCH', pathSegments, body);

  Future<Object?> _sendJson(
    String method,
    List<String> pathSegments,
    Map<String, Object?> body,
  ) => _send(
    method,
    pathSegments,
    writeBody: (request) async {
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonEncode(body)));
    },
  );

  Future<Object?> postFile(
    List<String> pathSegments, {
    required String field,
    required String filename,
    required List<int> bytes,
  }) => _send(
    'POST',
    pathSegments,
    writeBody: (request) async {
      final multipart = http.MultipartRequest('POST', request.uri)
        ..files.add(
          http.MultipartFile.fromBytes(field, bytes, filename: filename),
        );
      final stream = multipart.finalize();
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        multipart.headers[HttpHeaders.contentTypeHeader]!,
      );
      request.contentLength = multipart.contentLength;
      await request.addStream(stream);
    },
  );

  Future<Object?> _send(
    String method,
    List<String> pathSegments, {
    Map<String, String>? queryParameters,
    Future<void> Function(HttpClientRequest)? writeBody,
  }) async {
    final uri = baseUri.replace(
      pathSegments: [
        ...baseUri.pathSegments.where((segment) => segment.isNotEmpty),
        ...pathSegments,
      ],
      queryParameters: queryParameters,
    );
    final token = currentAccessToken == null
        ? accessToken
        : currentAccessToken!();
    try {
      return await _sendAttempt(method, uri, writeBody, token);
    } on ApiException catch (error) {
      final refresh = refreshAccessToken;
      if (error.statusCode != HttpStatus.unauthorized ||
          token == null ||
          refresh == null) {
        rethrow;
      }
      final updatedToken = await refresh(token);
      if (updatedToken == null) rethrow;
      return _sendAttempt(method, uri, writeBody, updatedToken);
    }
  }

  Future<Object?> _sendAttempt(
    String method,
    Uri uri,
    Future<void> Function(HttpClientRequest)? writeBody,
    String? token,
  ) async {
    final client = HttpClient();
    try {
      return await _request(
        client,
        method,
        uri,
        writeBody,
        token,
      ).timeout(timeout);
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
    Future<void> Function(HttpClientRequest)? writeBody,
    String? token,
  ) async {
    final request = await client.openUrl(method, uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (writeBody != null) await writeBody(request);

    final response = await request.close();
    final statusCode = response.statusCode;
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
