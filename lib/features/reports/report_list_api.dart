import '../../core/network/api_client.dart';
import 'report_list_entry.dart';

class ReportListApi {
  const ReportListApi(this.client);

  final ApiClient client;

  Future<List<ReportListEntry>> fetchAll() async {
    final entries = <String, ReportListEntry>{};
    var page = 1;
    while (true) {
      final response = await client.getJson(
        ['reports'],
        queryParameters: {'page': '$page', 'size': '10'},
      );
      if (response
          case {
            'items': final List items,
            'page': final int currentPage,
            'size': final int size,
            'total': final int total,
          }
          when currentPage == page && size > 0 && total >= 0) {
        for (final item in items) {
          final entry = _parseEntry(item);
          entries[entry.number] = entry;
        }
        if (items.isEmpty || page * size >= total) {
          return entries.values.toList();
        }
        page++;
      } else {
        throw const ApiException('제보 목록 응답을 읽을 수 없어요.');
      }
    }
  }

  ReportListEntry _parseEntry(Object? item) {
    if (item case {
      'id': final String id,
      'status': final String status,
      'location': final String location,
      'created_at': final String createdAt,
      'awaiting_info': final bool awaitingInfo,
    }) {
      final date = DateTime.tryParse(createdAt);
      final listStatus = switch (status) {
        'unreviewed' => ReportListStatus.unreviewed,
        'reviewing' => ReportListStatus.reviewing,
        'in_progress' => ReportListStatus.inProgress,
        'done' => ReportListStatus.completed,
        _ => null,
      };
      if (date != null && listStatus != null) {
        final title = item['title'];
        final equipment = item['equipment'];
        return ReportListEntry(
          number: id,
          title: title is String && title.trim().isNotEmpty
              ? title
              : '제목 없는 제보',
          location: equipment is String && equipment.trim().isNotEmpty
              ? '$location / $equipment'
              : location,
          receivedAt: date,
          status: listStatus,
          hasPendingRequest: awaitingInfo,
        );
      }
    }
    throw const ApiException('제보 목록에 읽을 수 없는 항목이 있어요.');
  }
}
