import 'dart:typed_data';

import '../../core/network/api_client.dart';
import '../../core/theme/app_typography.dart';

import 'package:flutter/material.dart';

import '../../core/widgets/worker_app_bar.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_button.dart';
import 'report_retry_page.dart';
import 'submitted_report.dart';

enum ReportDestination { home, myReports }

class ReportReviewPage extends StatefulWidget {
  const ReportReviewPage({
    super.key,
    required this.photo,
    required this.location,
    required this.equipment,
    required this.description,
    required this.onSubmitted,
    this.sendReport,
  });

  final Uint8List photo;
  final String location;
  final String equipment;
  final String description;
  final ValueChanged<SubmittedReport> onSubmitted;
  final Future<SubmittedReport> Function(SubmittedReport)? sendReport;

  @override
  State<ReportReviewPage> createState() => _ReportReviewPageState();
}

class _ReportReviewPageState extends State<ReportReviewPage> {
  static const _demoFailures = int.fromEnvironment('DEMO_REPORT_FAILURES');
  int _attempts = 0;
  bool _sending = false;
  String? _failureMessage;
  SubmittedReport? _receipt;

  Future<SubmittedReport> _sendDemo(SubmittedReport report) async {
    if (++_attempts <= _demoFailures) {
      throw const FormatException('Demo report failure');
    }
    return report;
  }

  Future<void> _submit(Uint8List photo, String location) async {
    if (_sending || _receipt != null) return;
    setState(() => _sending = true);
    final receivedAt = DateTime.now();
    final report = SubmittedReport(
      number: 'R-${receivedAt.microsecondsSinceEpoch}',
      receivedAt: receivedAt,
      photo: photo,
      location: location,
      equipment: widget.equipment,
      description: widget.description,
    );

    final SubmittedReport receipt;
    try {
      receipt = await (widget.sendReport ?? _sendDemo)(report);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _failureMessage = error is ApiException
            ? error.message
            : '연결 상태를 확인한 뒤 다시 시도해주세요.';
        _sending = false;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _receipt = receipt;
      _sending = false;
    });
    widget.onSubmitted(receipt);
  }

  void _finish(ReportDestination destination) {
    Navigator.of(context).pop(destination);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final receipt = _receipt;
    final number = receipt?.number;
    final isDemo = widget.sendReport == null;
    final failure = _failureMessage;
    if (failure != null && receipt == null) {
      return PopScope(
        canPop: !_sending,
        child: ReportRetryPage(
          photo: widget.photo,
          location: widget.location,
          onRetry: _submit,
          isSending: _sending,
          failureMessage: failure,
        ),
      );
    }
    final location =
        receipt?.locationAndEquipment ??
        (widget.equipment.isEmpty
            ? widget.location
            : '${widget.location} / ${widget.equipment}');
    const paleBlue = AppTheme.paleBlue;
    const blue = Color(0xFF1B64DA);
    const secondaryStyle = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(paleBlue),
      foregroundColor: WidgetStatePropertyAll(blue),
    );

    return PopScope(
      canPop: number == null && !_sending,
      child: Scaffold(
        appBar: const WorkerAppBar(),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            key: ValueKey(number != null),
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  number == null ? '내용 확인 후 제출' : '제보가 접수됐어요',
                  style: AppTypography.bold.copyWith(
                    fontSize: 27,
                    height: 1,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  number == null
                      ? '작성한 내용을 확인하고 제출해주세요.'
                      : isDemo
                      ? '데모 접수 결과입니다.'
                      : '관리자가 제보 내용을 확인할 예정이에요.',
                  style: AppTypography.regular.copyWith(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: SizedBox(
                    height: 128,
                    child: ColoredBox(
                      color: paleBlue,
                      child: number == null
                          ? Image.memory(
                              widget.photo,
                              fit: BoxFit.contain,
                              semanticLabel: '첨부 사진 1장',
                            )
                          : Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline,
                                    color: blue,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${isDemo ? '임시 접수 번호' : '접수 번호'} / $number',
                                    textAlign: TextAlign.center,
                                    style: AppTypography.bold.copyWith(
                                      color: blue,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (number == null) ...[
                  _ReportCard(title: '입력한 위치 · 설비', detail: location),
                  const SizedBox(height: 10),
                  _ReportCard(title: '상황 설명', detail: widget.description),
                  const SizedBox(height: 10),
                  const _ReportCard(
                    title: '제출 후 처리',
                    detail: '실제 접수 시 관리자가 제보 내용을 확인하고 현장 조치를 진행합니다.',
                    highlighted: true,
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    label: '제보 제출',
                    onPressed: () => _submit(widget.photo, widget.location),
                    isLoading: _sending,
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: '내용 수정',
                    onPressed: _sending
                        ? null
                        : () => Navigator.of(context).pop(),
                    variant: AppButtonVariant.secondary,
                    style: secondaryStyle,
                  ),
                ] else ...[
                  _ReportCard(
                    title: '현재 상태',
                    detail: '${isDemo ? '데모 접수 완료' : '접수 완료'}\n$location',
                  ),
                  const SizedBox(height: 10),
                  _ReportCard(
                    title: '제보 및 처리 이력',
                    detail: isDemo
                        ? '내 제보에서 이번에 접수한 데모 제보를 확인할 수 있어요.'
                        : '내 제보에서 접수한 제보의 진행 상황을 확인할 수 있어요.',
                    highlighted: true,
                  ),
                  const SizedBox(height: 14),
                  AppButton(
                    label: '내 제보 확인',
                    onPressed: () => _finish(ReportDestination.myReports),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: '홈으로',
                    onPressed: () => _finish(ReportDestination.home),
                    variant: AppButtonVariant.secondary,
                    style: secondaryStyle,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.detail,
    this.highlighted = false,
  });

  final String title;
  final String detail;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: BoxConstraints(minHeight: highlighted ? 84 : 76),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: highlighted ? AppTheme.paleBlue : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: highlighted ? null : Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.bold.copyWith(letterSpacing: 0, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            style: AppTypography.regular.copyWith(
              letterSpacing: 0,
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
