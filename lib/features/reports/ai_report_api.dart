import '../../core/network/api_client.dart';

typedef AiReport = ({int version, String source, Map<String, Object?> content});

class AiReportApi {
  const AiReportApi(this.client);

  final ApiClient client;

  Future<AiReport> fetchVersion(String reportId, int version) async {
    final response = await client.getJson([
      'reports',
      reportId,
      'ai-reports',
      '$version',
    ]);
    if (response
        case {
          'report_id': final String id,
          'version': final int returnedVersion,
          'source': final String source,
          'content': final Map<String, Object?> content,
        }
        when id == reportId && returnedVersion == version) {
      return (version: returnedVersion, source: source, content: content);
    }
    throw const ApiException('AI 보고서 본문을 읽을 수 없어요.');
  }
}
