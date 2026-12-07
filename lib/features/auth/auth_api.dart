import '../../core/network/api_client.dart';

class AuthApi {
  const AuthApi(this.client);

  final ApiClient client;

  Future<void> signOut() async {
    await client.postJson(['auth', 'logout'], const {});
  }

  Future<String> signIn(String email, String password) async {
    final response = await client.postJson(
      ['auth', 'login'],
      {'email': email, 'password': password},
    );
    if (response
        case {'token': final String token, 'user': {'role': final String role}}
        when token.trim().isNotEmpty) {
      if (role != 'worker') {
        throw const ApiException('작업자 계정으로 로그인해 주세요.');
      }
      return token;
    }
    throw const ApiException('로그인 응답을 읽을 수 없어요.');
  }
}
