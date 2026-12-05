import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/worker_app_bar.dart';
import 'report_back_button.dart';
import 'report_follow_up_page.dart';
import 'report_follow_up_request.dart';
import 'report_list_entry.dart';
import 'submitted_report.dart';

class ReportDetailPage extends StatefulWidget {
  const ReportDetailPage({
    super.key,
    required this.report,
    required this.status,
    this.pendingRequest,
    this.followUpResponse,
    required this.onFollowUpSubmitted,
  });

  final SubmittedReport report;
  final ReportListStatus status;
  final ReportFollowUpRequest? pendingRequest;
  final ReportFollowUpResponse? followUpResponse;
  final ValueChanged<ReportFollowUpResponse> onFollowUpSubmitted;

  @override
  State<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends State<ReportDetailPage> {
  late ReportFollowUpResponse? _response = widget.followUpResponse;

  Future<void> _openFollowUp(ReportFollowUpRequest request) async {
    final response = await Navigator.of(context).push<ReportFollowUpResponse>(
      MaterialPageRoute(builder: (_) => ReportFollowUpPage(request: request)),
    );
    if (!mounted || response == null) return;
    setState(() => _response = response);
    widget.onFollowUpSubmitted(response);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final report = widget.report;
    final request = widget.pendingRequest;
    final timestamp = formatReportTimestamp(report.receivedAt);
    final secondary = AppTypography.regular.copyWith(
      color: colors.onSurfaceVariant,
      fontSize: 12,
    );

    return Scaffold(
      appBar: const WorkerAppBar(),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: ReportBackButton(),
            ),
            Text(
              '제보 상세',
              style: AppTypography.bold.copyWith(
                fontSize: 27,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${report.number} · ${timestamp.date} ${timestamp.time}',
              style: secondary.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              report.description,
              style: AppTypography.bold.copyWith(
                fontSize: 17,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${report.locationAndEquipment} · ${widget.status.label}',
              style: secondary,
            ),
            const SizedBox(height: 20),
            if (request != null && _response == null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.paleBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '추가 정보 요청',
                      style: AppTypography.bold.copyWith(
                        fontSize: 16,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      request.message,
                      style: secondary.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: '추가 정보 보내기',
                        onPressed: () => _openFollowUp(request),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            _ReceiptTimeline(
              receiptTime: timestamp.time,
              request: request,
              response: _response,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptTimeline extends StatelessWidget {
  const _ReceiptTimeline({
    required this.receiptTime,
    required this.request,
    required this.response,
  });

  final String receiptTime;
  final ReportFollowUpRequest? request;
  final ReportFollowUpResponse? response;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '진행 타임라인',
            style: AppTypography.bold.copyWith(
              fontSize: 18,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          _TimelineEvent(
            timestamp: receiptTime,
            title: '제보 보고서 제출',
            description: '원본 사진 1장과 상황 설명을 보냈어요.',
          ),
          if (request case final pending?) ...[
            const SizedBox(height: 16),
            _TimelineEvent(
              timestamp: formatReportTimestamp(pending.requestedAt).time,
              title: '관리자 추가 정보 요청',
              description: '관리자가 사진이나 추가 설명을 요청했어요.',
            ),
          ],
          if (response case final submitted?) ...[
            const SizedBox(height: 16),
            _TimelineEvent(
              timestamp: formatReportTimestamp(submitted.submittedAt).time,
              title: '추가 정보 제출',
              description: [
                if (submitted.photo != null) '추가 사진 1장',
                if (submitted.description.isNotEmpty) submitted.description,
              ].join('\n'),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimelineEvent extends StatelessWidget {
  const _TimelineEvent({
    required this.timestamp,
    required this.title,
    required this.description,
  });

  final String timestamp;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: SvgPicture.asset(
            'assets/images/report_timeline_dot.svg',
            width: 12,
            height: 12,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          timestamp,
          style: AppTypography.bold.copyWith(
            color: ReportListStatus.unreviewed.foreground,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bold.copyWith(
                  color: colors.onSurface,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: AppTypography.regular.copyWith(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
