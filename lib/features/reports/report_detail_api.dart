import '../../core/network/api_client.dart';
import 'report_list_entry.dart';

typedef ReportDetailData = ({
  ReportListEntry report,
  String aiStatus,
  String? aiError,
  String? aiSummary,
});

typedef ReportTimelineItem = ({
  DateTime at,
  String type,
  String title,
  String? detail,
  int? infoRequestId,
  bool hasOriginalSubmission,
  int? infoResponseId,
  int? aiReportVersion,
});

class ReportDetailApi {
  const ReportDetailApi(this.client);

  final ApiClient client;

  Future<ReportDetailData> fetchDetail(String id) async {
    final response = await client.getJson(['reports', id]);
    if (response case {
      'id': final String number,
      'status': final String status,
      'location': final String location,
      'ai_status': final String aiStatus,
      'awaiting_info': final bool awaitingInfo,
      'times': {'submitted_at': final String submittedAt},
    }) {
      final date = DateTime.tryParse(submittedAt);
      final reportStatus = ReportListStatus.fromApi(status);
      if (date != null && reportStatus != null) {
        final summary = response['latest_ai_report'];
        final equipment = _text(response['equipment']);
        return (
          report: ReportListEntry(
            number: number,
            title: _text(response['title']) ?? '제목 없는 제보',
            location: equipment == null ? location : '$location / $equipment',
            receivedAt: date,
            status: reportStatus,
            hasPendingRequest: awaitingInfo,
          ),
          aiStatus: aiStatus,
          aiError: _text(response['ai_error']),
          aiSummary: summary is Map ? _text(summary['summary']) : null,
        );
      }
    }
    throw const ApiException('제보 상세 응답을 읽을 수 없어요.');
  }

  Future<List<ReportTimelineItem>> fetchTimeline(String id) async {
    final response = await client.getJson(['reports', id, 'timeline']);
    if (response case {'items': final List items}) {
      return items.map(_parseTimelineItem).toList();
    }
    throw const ApiException('진행 타임라인 응답을 읽을 수 없어요.');
  }

  ReportTimelineItem _parseTimelineItem(Object? item) {
    if (item case {
      'type': final String type,
      'at': final String at,
      'title': final String title,
    }) {
      final date = DateTime.tryParse(at);
      if (date != null) {
        return (
          at: date,
          type: type,
          title: title,
          detail: _text(item['detail']),
          hasOriginalSubmission: switch (item['ref']) {
            {'kind': 'submission'} => true,
            _ => false,
          },
          aiReportVersion: switch (item['ref']) {
            {'kind': 'ai_report', 'version': final int version}
                when version > 0 =>
              version,
            _ => null,
          },
          infoResponseId: switch (item['ref']) {
            {'kind': 'info_response', 'id': final int id} => id,
            _ => null,
          },
          infoRequestId: switch (item['ref']) {
            {'kind': 'info_request', 'id': final int id} => id,
            _ => null,
          },
        );
      }
    }
    throw const ApiException('진행 타임라인에 읽을 수 없는 항목이 있어요.');
  }

  String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;
}
