import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safety_report/app.dart';
import 'package:safety_report/features/auth/worker_shell.dart';
import 'package:safety_report/features/reports/my_reports_page.dart';
import 'package:safety_report/features/reports/report_detail_page.dart';
import 'package:safety_report/features/reports/report_follow_up_page.dart';
import 'package:safety_report/features/reports/report_follow_up_request.dart';
import 'package:safety_report/features/reports/report_list_entry.dart';
import 'package:safety_report/features/reports/report_review_page.dart';
import 'package:safety_report/features/reports/submitted_report.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Shows the splash before opening login', (tester) async {
    await tester.pumpWidget(const SafetyReportApp());
    expect(find.bySemanticsLabel('세이프로그'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('부여받은 계정으로 로그인하세요.'), findsOneWidget);
    for (final field in tester.widgetList<InputDecorator>(
      find.byType(InputDecorator),
    )) {
      expect(
        field.decoration.enabledBorder?.borderSide.color,
        const Color(0xFFE6EAF0),
      );
    }
    final inputs = find.byType(InputDecorator);
    expect(inputs, findsNWidgets(2));
    expect(tester.getSize(inputs.first).height, 39);
    expect(tester.getSize(inputs.last).height, 39);
    final notice = find.byKey(const ValueKey('login_access_notice'));
    expect(tester.getSize(notice).height, 78);

    final submit = find.widgetWithText(FilledButton, '로그인');
    expect(tester.getSize(submit).height, 46);
    final label = find.descendant(of: submit, matching: find.text('로그인'));
    final style = DefaultTextStyle.of(tester.element(label)).style;
    expect(style.fontFamily, 'Noto Sans KR');
    expect(style.fontSize, 14);
    expect(style.fontWeight, FontWeight.w700);
  });

  testWidgets('Checks email and password before submission', (tester) async {
    await tester.pumpWidget(const SafetyReportApp());
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, '로그인');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('이메일을 입력해 주세요.'), findsOneWidget);
    expect(find.text('비밀번호를 입력해 주세요.'), findsOneWidget);

    final inputs = find.byType(TextFormField);
    await tester.enterText(inputs.first, 'invalid');
    await tester.enterText(inputs.last, 'password');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('이메일 형식을 확인해 주세요.'), findsOneWidget);
    expect(
      find.byType(EditableText).evaluate().last.widget,
      isA<EditableText>().having(
        (field) => field.obscureText,
        'obscureText',
        true,
      ),
    );
  });

  testWidgets('Restores a demo session and clears it on logout', (
    tester,
  ) async {
    Future<void> launchApp() async {
      await tester.pumpWidget(const SafetyReportApp());
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
    }

    await launchApp();
    final fields = find.byType(TextFormField);
    final submit = find.widgetWithText(FilledButton, '로그인');
    await tester.enterText(fields.first, 'worker@example.com');
    await tester.enterText(fields.last, 'wrong');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('이메일 또는 비밀번호를 확인해 주세요.'), findsOneWidget);
    expect(find.text('안녕하세요, 현장님'), findsNothing);

    await tester.enterText(fields.last, 'demo1234');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('안녕하세요, 현장님'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await (await SharedPreferences.getInstance()).reload();
    await launchApp();
    expect(find.text('안녕하세요, 현장님'), findsOneWidget);
    expect(submit, findsNothing);

    expect(find.text('제보 처리 현황'), findsOneWidget);
    expect(find.text('최근 제보'), findsOneWidget);
    final create = find.widgetWithText(FilledButton, '+ 새 제보하기');
    await tester.scrollUntilVisible(create, 160);
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('이상 상황 제보'), findsOneWidget);
    final checkDraft = find.widgetWithText(FilledButton, '작성 내용 확인');
    await tester.ensureVisible(checkDraft);
    await tester.tap(checkDraft);
    await tester.pumpAndSettle();
    expect(find.text('사진을 첨부해 주세요.'), findsOneWidget);
    expect(find.text('위치를 입력해 주세요.'), findsOneWidget);
    expect(find.text('상황 설명을 입력해 주세요.'), findsOneWidget);
    final back = find.byTooltip('Back');
    await tester.ensureVisible(back);
    await tester.pumpAndSettle();
    await tester.tap(back);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, '내 정보'));
    await tester.pumpAndSettle();
    expect(find.text('김현장'), findsOneWidget);
    final logout = find.widgetWithText(FilledButton, '로그아웃');
    await tester.ensureVisible(logout);
    await tester.tap(logout);
    await tester.pumpAndSettle();
    expect(submit, findsOneWidget);
    expect(Navigator.of(tester.element(submit)).canPop(), isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await (await SharedPreferences.getInstance()).reload();
    await launchApp();
    expect(submit, findsOneWidget);
    expect(find.text('안녕하세요, 현장님'), findsNothing);
  });

  testWidgets('Reviews, edits and submits a demo report', (tester) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const picker = MethodChannel('plugins.flutter.io/image_picker');
    messenger.setMockMethodCallHandler(picker, (call) async {
      expect(call.method, 'pickImage');
      return File('assets/images/safelog_monogram.png').absolute.path;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(picker, null));

    Future<void> tapButton(String label) async {
      final button = find.widgetWithText(FilledButton, label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    Future<void> selectPhoto() async {
      await tester.runAsync(() async {
        final selectPhoto = find.widgetWithText(FilledButton, '사진 선택');
        await tester.ensureVisible(selectPhoto);
        await tester.tap(selectPhoto);
        await tester.pump();
        final preview = find.bySemanticsLabel('첨부 사진');
        for (
          var attempt = 0;
          attempt < 30 && preview.evaluate().isEmpty;
          attempt++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
        expect(preview, findsOneWidget);
      });
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const MaterialApp(home: WorkerShell()));
    expect(find.text('0건'), findsNWidgets(3));
    expect(find.textContaining('추가 정보 요청'), findsNothing);
    expect(find.text('아직 등록한 제보가 없어요.'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '내 제보'));
    await tester.pumpAndSettle();
    expect(find.text('등록한 제보가 없어요'), findsOneWidget);
    await tapButton('첫 제보 사진 촬영하기');
    expect(find.text('이상 상황 제보'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('등록한 제보가 없어요'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '홈'));
    await tester.pumpAndSettle();
    final create = find.widgetWithText(FilledButton, '+ 새 제보하기');
    await tester.scrollUntilVisible(create, 160);
    await tapButton('+ 새 제보하기');

    await selectPhoto();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'A동');
    await tester.enterText(fields.at(1), '펌프 P-02');
    await tester.enterText(fields.at(2), '바닥에 액체가 고여 있어요.');
    await tapButton('작성 내용 확인');
    expect(find.text('A동 / 펌프 P-02'), findsOneWidget);
    expect(find.bySemanticsLabel('첨부 사진 1장'), findsOneWidget);

    await tapButton('내용 수정');
    expect(find.text('바닥에 액체가 고여 있어요.'), findsOneWidget);
    expect(find.bySemanticsLabel('첨부 사진'), findsOneWidget);
    await tapButton('작성 내용 확인');
    await tapButton('제보 제출');
    expect(find.text('제보가 접수됐어요'), findsOneWidget);
    expect(find.textContaining('임시 접수 번호 / R-'), findsOneWidget);
    await tapButton('홈으로');
    expect(find.text('1건'), findsOneWidget);
    expect(find.text('0건'), findsNWidgets(2));
    expect(find.text('추가 정보 요청 1건'), findsOneWidget);
    expect(find.text('아직 등록한 제보가 없어요.'), findsNothing);

    final pendingRequest = find.widgetWithText(ListTile, '관리자 요청 내용 확인');
    await tester.ensureVisible(pendingRequest);
    await tester.pumpAndSettle();
    await tester.tap(pendingRequest);
    await tester.pumpAndSettle();
    expect(find.text('제보 상세'), findsOneWidget);
    expect(find.text('A동 / 펌프 P-02 · 처리 중'), findsOneWidget);
    expect(find.text('관리자가 입력한 추가 요청 내용이 여기에 표시됩니다.'), findsOneWidget);
    expect(find.text('관리자 추가 정보 요청'), findsOneWidget);
    await tapButton('추가 정보 보내기');
    expect(find.byType(ReportFollowUpPage), findsOneWidget);
    expect(find.text('관리자가 입력한 추가 요청 내용이 여기에 표시됩니다.'), findsOneWidget);
    await tapButton('추가 정보 보내기');
    expect(find.text('추가 사진이나 설명을 입력해 주세요.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '연결부 아래쪽에서 확인했습니다.');
    await tapButton('추가 정보 보내기');
    expect(find.byType(ReportFollowUpPage), findsNothing);
    expect(find.text('추가 정보 제출'), findsOneWidget);
    expect(find.text('연결부 아래쪽에서 확인했습니다.'), findsOneWidget);
    expect(find.text('관리자 추가 정보 요청'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '추가 정보 보내기'), findsNothing);
    final detailBack = find.byTooltip('Back');
    await tester.ensureVisible(detailBack);
    await tester.pumpAndSettle();
    await tester.tap(detailBack);
    await tester.pumpAndSettle();
    expect(find.text('제보 상세'), findsNothing);
    expect(find.text('추가 정보 요청 1건'), findsNothing);

    await tapButton('+ 새 제보하기');
    await selectPhoto();
    await tester.enterText(fields.at(0), 'B동');
    await tester.enterText(fields.at(2), '통로에 자재가 놓여 있어요.');
    await tapButton('작성 내용 확인');
    await tapButton('제보 제출');
    await tapButton('홈으로');
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('1건'), findsNWidgets(2));
    expect(find.text('0건'), findsOneWidget);
    final latestReport = find.text('통로에 자재가 놓여 있어요.');
    await tester.ensureVisible(latestReport);
    await tester.pumpAndSettle();
    await tester.tap(latestReport);
    await tester.pumpAndSettle();
    expect(find.text('B동 · 미확인'), findsOneWidget);
    expect(find.text('추가 정보 요청'), findsNothing);
    expect(find.text('바닥에 액체가 고여 있어요.'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, '내 제보'));
    await tester.pumpAndSettle();
    expect(find.text('등록한 제보가 없어요'), findsNothing);
    expect(find.text('추가 정보 필요'), findsNothing);
    expect(
      find.descendant(
        of: find.widgetWithText(InkWell, '바닥에 액체가 고여 있어요.'),
        matching: find.text('처리 중'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, '미확인'));
    await tester.pumpAndSettle();
    expect(find.text('바닥에 액체가 고여 있어요.'), findsNothing);
    expect(find.text('통로에 자재가 놓여 있어요.'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '처리 중'));
    await tester.pumpAndSettle();
    expect(find.text('통로에 자재가 놓여 있어요.'), findsNothing);
    expect(find.text('바닥에 액체가 고여 있어요.'), findsOneWidget);
    expect(find.textContaining('A동 / 펌프 P-02 · '), findsOneWidget);
    expect(find.text('내용 확인 후 제출'), findsNothing);
    expect(find.text('이상 상황 제보'), findsNothing);
    await tester.tap(find.text('바닥에 액체가 고여 있어요.'));
    await tester.pumpAndSettle();
    expect(find.text('제보 상세'), findsOneWidget);
    expect(find.bySemanticsLabel('제보 원본 사진'), findsNothing);
    expect(find.text('A동 / 펌프 P-02 · 처리 중'), findsOneWidget);
    expect(find.text('통로에 자재가 놓여 있어요.'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('등록한 제보의 진행 상황을 확인하세요.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '홈'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '내 제보'));
    await tester.pumpAndSettle();
    expect(find.text('바닥에 액체가 고여 있어요.'), findsOneWidget);
  });

  testWidgets('Filters report cards by processing status', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MyReportsPage(
            entries: [
              ReportListEntry(
                number: 'R-001',
                title: '액체 흔적',
                location: 'A동',
                receivedAt: DateTime(2026, 12, 5, 10, 20),
                status: ReportListStatus.unreviewed,
              ),
              ReportListEntry(
                number: 'R-002',
                title: '통로 자재',
                location: 'B동',
                receivedAt: DateTime(2026, 12, 5, 9),
                status: ReportListStatus.inProgress,
              ),
            ],
            onCreateReport: () {},
            onOpenReport: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('액체 흔적'), findsOneWidget);
    expect(find.text('A동 · 12.05 10:20'), findsOneWidget);
    expect(find.text('통로 자재'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '처리 중'));
    await tester.pumpAndSettle();
    expect(find.text('액체 흔적'), findsNothing);
    expect(find.text('통로 자재'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '완료'));
    await tester.pumpAndSettle();
    expect(find.text('이 상태의 제보가 없어요.'), findsOneWidget);
  });

  testWidgets('Shows the report details and receipt timestamp', (tester) async {
    final photo = File('assets/images/safelog_monogram.png').readAsBytesSync();
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          report: SubmittedReport(
            number: 'R-001',
            receivedAt: DateTime(2026, 12, 5, 10, 20),
            photo: photo,
            location: 'A동',
            equipment: '펌프 P-02',
            description: '배관 연결부 아래 액체 흔적',
          ),
          status: ReportListStatus.unreviewed,
          onFollowUpSubmitted: (_) {},
          pendingRequest: ReportFollowUpRequest(
            message: '추가 설명을 보내 주세요.',
            requestedAt: DateTime(2026, 12, 5, 10, 24),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('R-001 · 12.05 10:20'), findsOneWidget);
    expect(find.text('A동 / 펌프 P-02 · 미확인'), findsOneWidget);
    expect(find.text('배관 연결부 아래 액체 흔적'), findsOneWidget);
    expect(find.text('제보 보고서 제출'), findsOneWidget);
    expect(find.text('10:20'), findsOneWidget);
    expect(find.text('관리자 추가 정보 요청'), findsOneWidget);
    expect(find.text('10:24'), findsOneWidget);
    expect(find.bySemanticsLabel('제보 원본 사진'), findsNothing);
  });

  testWidgets(
    'Retries a failed report and records only the successful receipt',
    (tester) async {
      final photo = File('assets/images/safelog_monogram.png')
          .readAsBytesSync();
      final attempts = <SubmittedReport>[];
      final receipts = <SubmittedReport>[];
      await tester.pumpWidget(
        MaterialApp(
          home: ReportReviewPage(
            photo: photo,
            location: 'A동',
            equipment: '펌프 P-02',
            description: '연결부 아래에 액체가 고였어요.',
            onSubmitted: receipts.add,
            sendReport: (report) async {
              attempts.add(report);
              if (attempts.length < 3) {
                throw const FormatException('Test failure');
              }
              return report;
            },
          ),
        ),
      );

      Future<void> tapButton(String label) async {
        final button = find.widgetWithText(FilledButton, label);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tapButton('제보 제출');
      expect(find.text('제보 전송 실패'), findsOneWidget);
      expect(find.text('A동'), findsOneWidget);
      expect(find.bySemanticsLabel('다시 전송할 첨부 사진'), findsOneWidget);
      expect(receipts, isEmpty);

      await tester.enterText(find.byType(TextFormField), '');
      await tapButton('사진 다시 올리기');
      expect(find.text('위치를 입력해야 제출할 수 있습니다.'), findsOneWidget);
      expect(attempts, hasLength(1));
      await tester.enterText(find.byType(TextFormField), 'B동');
      await tapButton('사진 다시 올리기');
      expect(find.text('제보 전송 실패'), findsOneWidget);
      expect(find.text('B동'), findsOneWidget);
      expect(receipts, isEmpty);

      await tapButton('사진 다시 올리기');
      expect(find.text('제보가 접수됐어요'), findsOneWidget);
      expect(attempts, hasLength(3));
      final receipt = receipts.single;
      expect(receipt.location, 'B동');
      expect(receipt.equipment, '펌프 P-02');
      expect(receipt.description, '연결부 아래에 액체가 고였어요.');
      expect(receipt.photo, same(photo));
    },
  );
}
