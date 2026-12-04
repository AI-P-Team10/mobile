import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/widgets/app_button.dart';
import '../reports/report_create_page.dart';

class WorkerHomePage extends StatelessWidget {
  const WorkerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sectionStyle = theme.textTheme.titleMedium?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w700,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 27),
      children: [
        Text('안녕하세요, 현장님', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 14),
        Text('현장의 이상 상황을 사진으로 제보하세요.', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 20),
        Text('제보 처리 현황', style: sectionStyle),
        const Divider(height: 12, color: Color(0xFFE5EAF1)),
        const SizedBox(height: 6),
        const Row(
          children: [
            Expanded(
              child: _StatusCard(
                '미확인',
                2,
                Color(0xFF1B64DA),
                Color(0xFFEDF4FF),
              ),
            ),
            Icon(Icons.chevron_right, size: 10, color: Color(0xFF647184)),
            Expanded(
              child: _StatusCard(
                '처리중',
                1,
                Color(0xFFA65E17),
                Color(0xFFFFF4E6),
              ),
            ),
            Icon(Icons.chevron_right, size: 10, color: Color(0xFF647184)),
            Expanded(
              child: _StatusCard(
                '처리완료',
                1,
                Color(0xFF087E64),
                Color(0xFFE8F8F3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        Text('최근 제보', style: sectionStyle),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(minHeight: 86),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFDFE5EE)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '배관 연결부 아래 액체 흔적',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'A동 / 펌프 P-02 · 11.30 10:20',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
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
                  color: const Color(0xFFEDF4FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '미확인',
                  style: TextStyle(
                    color: Color(0xFF1B64DA),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 43),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFEDF4FF),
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
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                            letterSpacing: -0.46,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '사진과 상황 설명을 보내면\n관리자가 제보 내용을 확인해요.',
                          style: TextStyle(
                            color: Color(0xFF8B95A1),
                            fontSize: 12,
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
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ReportCreatePage(),
                  ),
                ),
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
  const _StatusCard(this.label, this.count, this.foreground, this.background);

  final String label;
  final int count;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: foreground, fontWeight: FontWeight.w700);
    return Container(
      constraints: const BoxConstraints(minHeight: 94),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: style.copyWith(fontSize: 16)),
          Text('$count건', style: style.copyWith(fontSize: 27)),
        ],
      ),
    );
  }
}
