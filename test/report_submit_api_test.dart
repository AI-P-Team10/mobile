import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/core/network/api_client.dart';
import 'package:safety_report/features/reports/report_submit_api.dart';
import 'package:safety_report/features/reports/submitted_report.dart';

void main() {
  test('reuses the upload on retry and returns the server receipt', () async {
    final client = _SubmissionClient();
    final api = ReportSubmitApi(client);
    final draft = SubmittedReport(
      number: 'R-local',
      receivedAt: DateTime.utc(2026, 12, 7),
      photo: Uint8List.fromList([1, 2, 3]),
      location: 'A동 통로',
      equipment: '',
      description: '바닥에 물이 고여 있습니다.',
    );

    await expectLater(api.submit(draft), throwsA(isA<ApiException>()));
    final receipt = await api.submit(draft);

    expect(client.uploads, 1);
    expect(client.requests, hasLength(2));
    expect(client.requests.last, {
      'file_ids': [12],
      'location': draft.location,
      'equipment': null,
      'description': draft.description,
    });
    expect(receipt.number, 'R-021');
    expect(receipt.receivedAt, DateTime.parse('2026-12-07T12:30:00+09:00'));
  });
}

class _SubmissionClient extends ApiClient {
  _SubmissionClient()
    : super(baseUri: Uri.parse('https://example.test/api/v1'));

  int uploads = 0;
  final requests = <Map<String, Object?>>[];

  @override
  Future<Object?> postFile(
    List<String> pathSegments, {
    required String field,
    required String filename,
    required List<int> bytes,
  }) async {
    expect(pathSegments, ['files']);
    uploads++;
    return {'id': 12};
  }

  @override
  Future<Object?> postJson(
    List<String> pathSegments,
    Map<String, Object?> body,
  ) async {
    expect(pathSegments, ['reports']);
    requests.add(body);
    if (requests.length == 1) {
      throw const ApiException('다시 시도해 주세요.', statusCode: 503);
    }
    return {'id': 'R-021', 'created_at': '2026-12-07T12:30:00+09:00'};
  }
}
