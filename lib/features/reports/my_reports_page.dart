import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';

enum ReportListStatus {
  unreviewed('미확인', Color(0xFF1B64DA), AppTheme.paleBlue),
  inProgress('처리 중', Color(0xFFA65E17), Color(0xFFFFF4E6)),
  completed('완료', Color(0xFF087E64), Color(0xFFE8F8F3));

  const ReportListStatus(this.label, this.foreground, this.background);

  final String label;
  final Color foreground;
  final Color background;
}

class ReportListEntry {
  const ReportListEntry({
    required this.title,
    required this.location,
    required this.receivedAt,
    required this.status,
  });

  final String title;
  final String location;
  final DateTime receivedAt;
  final ReportListStatus status;
}

class MyReportsPage extends StatefulWidget {
  const MyReportsPage({
    super.key,
    required this.entries,
    required this.onCreateReport,
  });

  final List<ReportListEntry> entries;
  final VoidCallback onCreateReport;

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  ReportListStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final empty = widget.entries.isEmpty;
    final results = widget.entries.where(
      (entry) => _filter == null || entry.status == _filter,
    );
    final descriptionStyle = AppTypography.regular.copyWith(
      fontSize: 13,
      color: colors.onSurfaceVariant,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      children: [
        Text(
          empty ? '등록한 제보가 없어요' : '내 제보',
          style: AppTypography.bold.copyWith(
            fontSize: 27,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          empty ? '현장에서 발견한 이상 상황을 알려주세요.' : '등록한 제보의 진행 상황을 확인하세요.',
          style: descriptionStyle,
        ),
        if (empty) ...[
          const SizedBox(height: 18),
          Container(
            constraints: const BoxConstraints(minHeight: 195),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.paleBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 30,
                  height: 23,
                  alignment: const Alignment(0, -0.65),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.primary),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.primary, width: 0.7),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '아직 등록한 제보가 없습니다',
                  textAlign: TextAlign.center,
                  style: AppTypography.bold.copyWith(
                    fontSize: 12,
                    color: ReportListStatus.unreviewed.foreground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('사진으로 현장을 살피고\n관리자에게 상황을 전달할 수 있어요.', style: descriptionStyle),
          const SizedBox(height: 24),
          AppButton(label: '첫 제보 사진 촬영하기', onPressed: widget.onCreateReport),
        ] else ...[
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (index, status) in <ReportListStatus?>[
                null,
                ...ReportListStatus.values,
              ].indexed) ...[
                if (index > 0) const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    selected: _filter == status,
                    child: TextButton(
                      onPressed: () => setState(() => _filter = status),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        foregroundColor: status?.foreground ?? colors.onSurface,
                        backgroundColor: status?.background ?? Colors.white,
                        textStyle: AppTypography.bold.copyWith(fontSize: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: _filter == status
                            ? BorderSide(
                                color:
                                    status?.foreground ??
                                    colors.onSurfaceVariant,
                              )
                            : null,
                      ),
                      child: Text(
                        status?.label ?? '전체',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                '이 상태의 제보가 없어요.',
                textAlign: TextAlign.center,
                style: descriptionStyle,
              ),
            ),
          for (final entry in results) ...[
            _ReportListCard(entry: entry),
            const SizedBox(height: 13),
          ],
        ],
      ],
    );
  }
}

class _ReportListCard extends StatelessWidget {
  const _ReportListCard({required this.entry});

  final ReportListEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final received = entry.receivedAt.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final date = '${twoDigits(received.month)}.${twoDigits(received.day)}';
    final time = '${twoDigits(received.hour)}:${twoDigits(received.minute)}';

    return Container(
      constraints: const BoxConstraints(minHeight: 91),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            entry.title,
            style: AppTypography.bold.copyWith(
              fontSize: 14,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${entry.location} · $date $time',
                    style: AppTypography.regular.copyWith(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minWidth: 74, minHeight: 32),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: entry.status.background,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  entry.status.label,
                  style: AppTypography.bold.copyWith(
                    fontSize: 12,
                    color: entry.status.foreground,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
