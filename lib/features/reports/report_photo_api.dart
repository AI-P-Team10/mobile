import '../../core/network/api_client.dart';

class ReportPhotoApi {
  const ReportPhotoApi(this.client);

  final ApiClient client;
  static const _maxBytes = 10 * 1024 * 1024;

  Future<int> upload(List<int> bytes, {String filename = 'photo'}) async {
    if (bytes.isEmpty) {
      throw const ApiException('업로드할 사진을 다시 선택해 주세요.');
    }
    if (bytes.length > _maxBytes) {
      throw const ApiException('사진은 10MB 이하만 올릴 수 있습니다.');
    }

    final response = await client.postFile(
      ['files'],
      field: 'file',
      filename: filename,
      bytes: bytes,
    );
    if (response case {'id': final int id} when id > 0) return id;
    throw const ApiException('사진 업로드 응답에서 파일 ID를 확인할 수 없어요.');
  }
}
