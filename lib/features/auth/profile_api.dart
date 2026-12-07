import '../../core/network/api_client.dart';

typedef WorkerProfile = ({
  String name,
  String role,
  String? team,
  String? site,
  String? phone,
});

class ProfileApi {
  const ProfileApi(this.client);

  final ApiClient client;

  Future<WorkerProfile> fetch() async => _parse(await client.getJson(['me']));

  Future<WorkerProfile> savePhone(String phone) async =>
      _parse(await client.patchJson(['me'], {'phone': phone}));

  WorkerProfile _parse(Object? response) {
    if (response case {
      'name': final String name,
      'role': final String role,
      'team': final String? team,
      'site': final String? site,
      'phone': final String? phone,
    }) {
      return (name: name, role: role, team: team, site: site, phone: phone);
    }
    throw const ApiException('계정 정보를 읽을 수 없어요.');
  }
}
