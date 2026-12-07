import '../../core/network/api_client.dart';
import '../reports/report_list_entry.dart';

typedef WorkerHomeSummary = ({
  int unreviewed,
  int inProgress,
  ReportListEntry? latest,
});

class WorkerHomeApi {
  const WorkerHomeApi(this.client);

  final ApiClient client;

  Future<WorkerHomeSummary> fetchSummary() async {
    final response = await client.getJson(['me', 'summary']);
    if (response
        case {
          'counts': {
            'unreviewed': final int unreviewed,
            'in_progress': final int inProgress,
          },
          'recent': final List recent,
        }
        when unreviewed >= 0 && inProgress >= 0) {
      return (
        unreviewed: unreviewed,
        inProgress: inProgress,
        latest: recent.isEmpty ? null : _parseRecent(recent.first),
      );
    }
    throw const ApiException('홈 제보 현황을 읽을 수 없어요.');
  }

  ReportListEntry _parseRecent(Object? item) {
    if (item case {
      'id': final String id,
      'location': final String location,
      'status': final String status,
      'created_at': final String createdAt,
    }) {
      final date = DateTime.tryParse(createdAt);
      final listStatus = ReportListStatus.fromApi(status);
      if (date != null && listStatus != null) {
        final title = item['title'];
        return ReportListEntry(
          number: id,
          title: title is String && title.trim().isNotEmpty
              ? title
              : '제목 없는 제보',
          location: location,
          receivedAt: date,
          status: listStatus,
        );
      }
    }
    throw const ApiException('최근 제보를 읽을 수 없어요.');
  }
}
