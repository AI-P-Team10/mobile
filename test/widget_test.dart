import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/app.dart';

void main() {
  testWidgets('Shows the safety report start page', (tester) async {
    await tester.pumpWidget(const SafetyReportApp());

    expect(find.text('현장 안전 제보'), findsOneWidget);
    expect(find.text('현장의 이상 상황을 사진으로 제보하세요.'), findsOneWidget);
  });
}
