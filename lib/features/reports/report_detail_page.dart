import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/worker_app_bar.dart';
import 'report_list_entry.dart';
import 'submitted_report.dart';

class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({
    super.key,
    required this.report,
    required this.status,
  });

  final SubmittedReport report;
  final ReportListStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 3),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: SvgPicture.asset(
                  'assets/images/report_back.svg',
                  width: 7,
                  height: 12,
                  fit: BoxFit.fill,
                ),
              ),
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
              '${report.locationAndEquipment} · ${status.label}',
              style: secondary,
            ),
            const SizedBox(height: 20),
            _ReceiptTimeline(time: timestamp.time),
            const SizedBox(height: 14),
            Text(
              '첨부 사진',
              style: AppTypography.bold.copyWith(
                fontSize: 18,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ColoredBox(
                color: AppTheme.paleBlue,
                child: Image.memory(
                  report.photo,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.contain,
                  semanticLabel: '제보 원본 사진',
                  errorBuilder: (context, error, stackTrace) => SizedBox(
                    height: 180,
                    child: Center(
                      child: Text('사진을 표시할 수 없어요.', style: secondary),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptTimeline extends StatelessWidget {
  const _ReceiptTimeline({required this.time});

  final String time;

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
          Row(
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
                time,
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
                      '제보 보고서 제출',
                      style: AppTypography.bold.copyWith(
                        color: colors.onSurface,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '원본 사진 1장과 상황 설명을 보냈어요.',
                      style: AppTypography.regular.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
