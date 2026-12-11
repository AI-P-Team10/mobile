import '../../core/network/api_client.dart';

import 'auth_tokens.dart';

class AuthApi {
  const AuthApi(this.client);

  final ApiClient client;

  Future<void> signOut() async {
    await client.postJson(['auth', 'logout'], const {});
  }

  Future<AuthTokens> refresh(String refreshToken) async {
    final response = await client.postJson(
      ['auth', 'refresh'],
      {'refresh_token': refreshToken},
    );
    if (response
        case {
          'token': final String access,
          'refresh_token': final String refresh,
        }
        when access.trim().isNotEmpty && refresh.trim().isNotEmpty) {
      return AuthTokens(access, refresh);
    }
    throw const ApiException('토큰 갱신 응답을 읽을 수 없어요.');
  }

  Future<AuthTokens> signIn(String email, String password) async {
    final response = await client.postJson(
      ['auth', 'login'],
      {'email': email, 'password': password},
    );
    if (response
        case {
              'token': final String token,
              'user': {'role': final String role},
            } &&
            final Map data
        when token.trim().isNotEmpty) {
      if (role != 'worker') {
        throw const ApiException('작업자 계정으로 로그인해 주세요.');
      }
      final refreshToken = data['refresh_token'];
      return AuthTokens(
        token,
        refreshToken is String && refreshToken.trim().isNotEmpty
            ? refreshToken
            : null,
      );
    }
    throw const ApiException('로그인 응답을 읽을 수 없어요.');
  }
}
