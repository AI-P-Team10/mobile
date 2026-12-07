import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../reports/report_list_entry.dart';
import 'worker_home_api.dart';

class WorkerHomePage extends StatelessWidget {
  const WorkerHomePage({
    super.key,
    required this.entries,
    this.summary,
    required this.onCreateReport,
    required this.onOpenReport,
  });

  final List<ReportListEntry> entries;
  final WorkerHomeSummary? summary;

  final VoidCallback onCreateReport;
  final ValueChanged<ReportListEntry> onOpenReport;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sectionStyle = AppTypography.bold.copyWith(
      letterSpacing: 0,
      fontSize: 18,
      color: colors.onSurface,
    );
    final homeSummary = summary;
    final counts = {
      ReportListStatus.completed: entries
          .where((entry) => entry.status == ReportListStatus.completed)
          .length,
      ReportListStatus.unreviewed:
          homeSummary?.unreviewed ??
          entries
              .where((entry) => entry.status == ReportListStatus.unreviewed)
              .length,
      ReportListStatus.inProgress:
          homeSummary?.inProgress ??
          entries
              .where(
                (entry) => entry.status.group == ReportListStatus.inProgress,
              )
              .length,
    };
    final latest = homeSummary == null
        ? entries.firstOrNull
        : homeSummary.latest;

    final pending = entries.where((entry) => entry.hasPendingRequest).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 27),
      children: [
        Text(
          '안녕하세요, 현장님',
          style: AppTypography.bold.copyWith(
            fontSize: 27,
            color: colors.onSurface,
            height: 1,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '현장의 이상 상황을 사진으로 제보하세요.',
          style: AppTypography.regular.copyWith(
            fontSize: 13,
            color: colors.onSurfaceVariant,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 20),
        Text('제보 처리 현황', style: sectionStyle),
        const Divider(height: 1, color: Color(0xFFE5EAF1)),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final (index, status) in ReportListStatus.groups.indexed) ...[
              if (index > 0)
                Icon(
                  Icons.chevron_right,
                  size: 10,
                  color: colors.onSurfaceVariant,
                ),
              Expanded(child: _StatusCard(status, counts[status] ?? 0)),
            ],
          ],
        ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('추가 정보 요청 ${pending.length}건', style: sectionStyle),
          const SizedBox(height: 10),
          for (final entry in pending)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppTheme.paleBlue,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: ValueKey('pending-request-${entry.number}'),
                  title: Text(
                    entry.title,
                    style: AppTypography.bold.copyWith(
                      fontSize: 14,
                      color: colors.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    '관리자 요청 내용 확인',
                    style: AppTypography.regular.copyWith(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: colors.onSurfaceVariant,
                  ),
                  onTap: () => onOpenReport(entry),
                ),
              ),
            ),
        ],
        const SizedBox(height: 30),
        Text('최근 제보', style: sectionStyle),
        const SizedBox(height: 10),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFDFE5EE)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: latest == null ? null : () => onOpenReport(latest),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 86),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: latest == null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '아직 등록한 제보가 없어요.',
                          style: AppTypography.regular.copyWith(
                            fontSize: 13,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  latest.title,
                                  style: AppTypography.bold.copyWith(
                                    letterSpacing: 0,
                                    fontSize: 14,
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  latest.locationAndTime,
                                  style: AppTypography.regular.copyWith(
                                    letterSpacing: 0,
                                    color: colors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: latest.status.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              latest.status.label,
                              style: AppTypography.bold.copyWith(
                                color: latest.status.foreground,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 43),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.paleBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '현장의 이상 상황을\n제보해 주세요',
                          style: AppTypography.bold.copyWith(
                            fontSize: 23,
                            color: colors.onSurface,
                            height: 1.5,
                            letterSpacing: -0.46,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '사진과 상황 설명을 보내면\n관리자가 제보 내용을 확인해요.',
                          style: AppTypography.regular.copyWith(
                            color: const Color(0xFF8B95A1),
                            fontSize: 12,
                            letterSpacing: -0.24,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SvgPicture.asset(
                    'assets/images/report_shield.svg',
                    width: 76,
                    height: 76,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              AppButton(
                label: '+ 새 제보하기',
                onPressed: onCreateReport,
                textStyle: AppTypography.bold.copyWith(fontSize: 14),
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll(Size(0, 50)),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard(this.status, this.count);

  final ReportListStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bold.copyWith(color: status.foreground);
    return Container(
      constraints: const BoxConstraints(minHeight: 94),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (status) {
            ReportListStatus.unreviewed => status.label,
            ReportListStatus.reviewing || ReportListStatus.inProgress => '처리중',
            ReportListStatus.completed => '처리완료',
          }, style: style.copyWith(fontSize: 16)),
          Text('$count건', style: style.copyWith(fontSize: 27)),
        ],
      ),
    );
  }
}
