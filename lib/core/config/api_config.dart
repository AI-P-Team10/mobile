abstract final class ApiConfig {
  static const _baseUrl = String.fromEnvironment('API_BASE_URL');
  static bool get hasServer => _baseUrl.trim().isNotEmpty;

  static Uri? get baseUri {
    final value = _baseUrl.trim();
    if (value.isEmpty) return null;

    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException(
        'API_BASE_URL must be an absolute HTTP(S) URL without credentials, '
        'a query, or a fragment.',
      );
    }

    return uri;
  }
}
