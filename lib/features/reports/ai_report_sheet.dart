import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_typography.dart';
import 'ai_report_api.dart';

class AiReportSheet extends StatefulWidget {
  const AiReportSheet({super.key, required this.load});

  final Future<AiReport> Function() load;

  @override
  State<AiReportSheet> createState() => _AiReportSheetState();
}

class _AiReportSheetState extends State<AiReportSheet> {
  late Future<AiReport> _report = widget.load();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: FutureBuilder<AiReport>(
          future: _report,
          builder: (context, snapshot) {
            final report = snapshot.data;
            final error = snapshot.error;
            return ListView(
              shrinkWrap: true,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'AI 보고서',
                        style: AppTypography.bold.copyWith(fontSize: 20),
                      ),
                    ),
                    IconButton(
                      tooltip: '닫기',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (snapshot.connectionState != ConnectionState.done)
                  const Center(child: CircularProgressIndicator())
                else if (error != null) ...[
                  Text(
                    error is ApiException ? error.message : '보고서를 불러오지 못했어요.',
                  ),
                  TextButton(
                    onPressed: () => setState(() => _report = widget.load()),
                    child: const Text('다시 시도'),
                  ),
                ] else if (report != null)
                  ..._reportContent(report),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _reportContent(AiReport report) {
    final content = report.content;
    final source = switch (report.source) {
      'ai' => 'AI 초안',
      'manager_edit' => '관리자 수정본',
      _ => '보고서',
    };
    final risk = content['risk'];
    final observations = [
      for (final item in _list(content['observations']))
        if (item case {'text': final String text})
          [
            switch (item['source']) {
              'photo' => '사진',
              'description' => '작업자 설명',
              _ => '',
            },
            switch (item['certainty']) {
              'confirmed' => '확인됨',
              'inferred' => '추정',
              _ => '',
            },
            text,
          ].where((value) => value.isNotEmpty).join(' · '),
    ];
    final hazards = [
      for (final item in _list(content['hazards']))
        if (item case {'text': final String text})
          [
            switch (item['category']) {
              'machine' => '설비',
              'media' => '작업환경',
              'man' => '사람',
              'management' => '관리',
              _ => '',
            },
            text,
          ].where((value) => value.isNotEmpty).join(' · '),
    ];

    return [
      Text('$source · v${report.version}'),
      if (content['title'] case final String title)
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          child: Text(title, style: AppTypography.bold.copyWith(fontSize: 18)),
        ),
      if (content['photo_matches'] == false)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            '사진과 설명이 다를 수 있음',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      _section('요약', _text(content['report_summary'])),
      _section('사진 확인', _text(content['photo_summary'])),
      _section('예상 사고 유형', _text(content['accident_type'])),
      _section('관찰 내용', observations, bullets: true),
      _section('유해·위험 요인', hazards, bullets: true),
      if (risk is Map)
        _section('위험성 판단', [
          if (_riskLevel(risk['level']) case final level?) '위험도 · $level',
          if (_riskLevel(risk['likelihood']) case final level?) '가능성 · $level',
          if (_riskLevel(risk['severity']) case final level?) '중대성 · $level',
          ..._text(risk['reason']),
        ]),
      _section(
        '즉시 조치 권고',
        _list(content['immediate_actions']).whereType<String>(),
        bullets: true,
      ),
      _section(
        '현장 확인 사항',
        _list(content['check_items']).whereType<String>(),
        bullets: true,
      ),
      _section('판단 한계', _text(content['limitations'])),
    ];
  }

  List<Object?> _list(Object? value) => value is List ? value : const [];

  List<String> _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? [value] : const [];

  String? _riskLevel(Object? value) => switch (value) {
    'high' => '상',
    'medium' => '중',
    'low' => '하',
    _ => null,
  };

  Widget _section(
    String title,
    Iterable<String> values, {
    bool bullets = false,
  }) {
    if (values.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.bold.copyWith(fontSize: 14)),
          const SizedBox(height: 4),
          for (final value in values)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(bullets ? '• $value' : value),
            ),
        ],
      ),
    );
  }
}
