import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_typography.dart';
import 'report_submission_api.dart';

class ReportSubmissionSheet extends StatefulWidget {
  const ReportSubmissionSheet({
    super.key,
    required this.title,
    required this.load,
  });

  final String title;
  final Future<ReportSubmission> Function() load;

  @override
  State<ReportSubmissionSheet> createState() => _ReportSubmissionSheetState();
}

class _ReportSubmissionSheetState extends State<ReportSubmissionSheet> {
  late Future<ReportSubmission> _submission = widget.load();

  void _retry() => setState(() => _submission = widget.load());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: FutureBuilder<ReportSubmission>(
          future: _submission,
          builder: (context, snapshot) {
            final submission = snapshot.data;
            final error = snapshot.error;
            return ListView(
              shrinkWrap: true,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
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
                const SizedBox(height: 12),
                if (snapshot.connectionState != ConnectionState.done)
                  const Center(child: CircularProgressIndicator())
                else if (error != null) ...[
                  Text(
                    error is ApiException ? error.message : '제출 내용을 불러오지 못했어요.',
                  ),
                  TextButton(onPressed: _retry, child: const Text('다시 시도')),
                ] else if (submission != null) ...[
                  if (submission.location case final location?)
                    _textSection('위치', location),
                  if (submission.equipment case final equipment?)
                    _textSection('설비명', equipment),
                  if (submission.description case final description?)
                    _textSection('상황 설명', description),
                  if (submission.photos.isNotEmpty)
                    Text(
                      '첨부 사진',
                      style: AppTypography.bold.copyWith(fontSize: 14),
                    ),
                  for (final photo in submission.photos)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          photo.toString(),
                          fit: BoxFit.contain,
                          semanticLabel: '제출한 사진',
                          loadingBuilder: (context, child, progress) =>
                              progress == null
                              ? child
                              : const SizedBox(
                                  height: 120,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                          errorBuilder: (context, error, stackTrace) => Column(
                            children: [
                              const Text('첨부 사진을 불러오지 못했어요.'),
                              TextButton(
                                onPressed: _retry,
                                child: const Text('다시 시도'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _textSection(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.bold.copyWith(fontSize: 14)),
        const SizedBox(height: 4),
        Text(value),
      ],
    ),
  );
}
