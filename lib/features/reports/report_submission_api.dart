import '../../core/network/api_client.dart';

typedef ReportSubmission = ({
  String? location,
  String? equipment,
  String? description,
  List<Uri> photos,
});

class ReportSubmissionApi {
  const ReportSubmissionApi(this.client);

  final ApiClient client;

  Future<ReportSubmission> fetchOriginal(String reportId) async =>
      _parse(await client.getJson(['reports', reportId, 'submission']));

  Future<ReportSubmission> fetchResponse(int responseId) async =>
      _parse(await client.getJson(['info-responses', '$responseId']));

  ReportSubmission _parse(Object? response) {
    if (response case {'photos': final List photos}) {
      return (
        location: _text(response['location']),
        equipment: _text(response['equipment']),
        description: _text(response['description']),
        photos: photos.map(_photoUri).toList(),
      );
    }
    throw const ApiException('제출 내용을 읽을 수 없어요.');
  }

  Uri _photoUri(Object? photo) {
    if (photo case {'url': final String url}) {
      final relative = Uri.tryParse(url);
      if (relative != null &&
          !relative.hasScheme &&
          !relative.hasAuthority &&
          !relative.hasFragment) {
        final base = client.baseUri;
        final basePath = base.path.endsWith('/')
            ? base.path.substring(0, base.path.length - 1)
            : base.path;
        final path = relative.path;
        if (path.startsWith('/files/') || path.startsWith('$basePath/files/')) {
          return base.replace(
            path: path.startsWith('/files/') ? '$basePath$path' : path,
            query: relative.query,
          );
        }
      }
    }
    throw const ApiException('첨부 사진 주소를 확인할 수 없어요.');
  }

  String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
}
