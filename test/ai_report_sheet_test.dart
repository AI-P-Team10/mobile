import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/core/network/api_client.dart';
import 'package:safety_report/features/reports/ai_report_api.dart';
import 'package:safety_report/features/reports/ai_report_sheet.dart';

void main() {
  testWidgets('shows the selected version, its source and risk details', (
    tester,
  ) async {
    final client = _AiReportClient();
    final api = AiReportApi(client);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AiReportSheet(load: () => api.fetchVersion('R-001', 2)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(client.path, ['reports', 'R-001', 'ai-reports', '2']);
    expect(find.text('관리자 수정본 · v2'), findsOneWidget);
    expect(find.text('사진과 설명이 다를 수 있음'), findsOneWidget);
    expect(find.text('• 사진 · 추정 · 액체 종류 확인 필요'), findsOneWidget);
    expect(find.text('• 작업환경 · 미끄러짐 위험'), findsOneWidget);
  });
}

class _AiReportClient extends ApiClient {
  _AiReportClient() : super(baseUri: Uri.parse('https://example.test/api/v1'));

  List<String>? path;

  @override
  Future<Object?> getJson(
    List<String> pathSegments, {
    Map<String, String>? queryParameters,
  }) async {
    path = pathSegments;
    return {
      'report_id': 'R-001',
      'version': 2,
      'source': 'manager_edit',
      'content': <String, Object?>{
        'title': '배관 주변 액체',
        'photo_matches': false,
        'observations': [
          {'text': '액체 종류 확인 필요', 'source': 'photo', 'certainty': 'inferred'},
        ],
        'hazards': [
          {'category': 'media', 'text': '미끄러짐 위험'},
        ],
      },
    };
  }
}
