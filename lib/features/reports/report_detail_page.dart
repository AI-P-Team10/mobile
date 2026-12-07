import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/worker_app_bar.dart';
import 'ai_report_api.dart';
import 'ai_report_sheet.dart';
import 'report_back_button.dart';
import 'report_detail_api.dart';
import 'report_follow_up_api.dart';
import 'report_follow_up_page.dart';
import 'report_follow_up_request.dart';
import 'report_list_entry.dart';
import 'report_submission_api.dart';
import 'report_submission_sheet.dart';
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

class ApiReportDetailPage extends StatefulWidget {
  const ApiReportDetailPage({
    super.key,
    required this.reportId,
    required this.client,
    required this.onFollowUpSubmitted,
  });

  final String reportId;
  final ApiClient client;
  final VoidCallback onFollowUpSubmitted;

  @override
  State<ApiReportDetailPage> createState() => _ApiReportDetailPageState();
}

class _ApiReportDetailPageState extends State<ApiReportDetailPage> {
  late final _api = ReportDetailApi(widget.client);
  late final Future<ReportSubmission> _originalSubmission = _fetchOriginal();

  Future<ReportSubmission> _fetchOriginal() =>
      ReportSubmissionApi(widget.client).fetchOriginal(widget.reportId);
  ReportDetailData? _detail;
  List<ReportTimelineItem> _timeline = const [];
  String? _error;
  Timer? _pollTimer;
  int _loadVersion = 0;
  int? _submittedRequestId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool polling = false}) async {
    final version = ++_loadVersion;
    _pollTimer?.cancel();
    if (_error != null) setState(() => _error = null);
    try {
      final detail = await _api.fetchDetail(widget.reportId);
      if (!mounted || version != _loadVersion) return;
      final pending = detail.aiStatus == 'pending';
      final timeline = polling && pending
          ? _timeline
          : await _api.fetchTimeline(widget.reportId);
      if (!mounted || version != _loadVersion) return;
      setState(() {
        _detail = detail;
        _timeline = timeline;
      });
      if (pending) {
        _pollTimer = Timer(
          const Duration(seconds: 4),
          () => _load(polling: true),
        );
      }
    } on ApiException catch (error) {
      if (mounted && version == _loadVersion) {
        setState(() => _error = error.message);
      }
    }
  }

  Future<void> _openRemoteFollowUp(int requestId) async {
    final response = await Navigator.of(context).push<ReportFollowUpResponse>(
      MaterialPageRoute(
        builder: (_) => _RemoteFollowUpPage(
          reportId: widget.reportId,
          api: ReportFollowUpApi(widget.client, requestId),
        ),
      ),
    );
    if (!mounted || response == null) return;
    setState(() => _submittedRequestId = requestId);
    widget.onFollowUpSubmitted();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final error = _error;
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
            Text('제보 상세', style: AppTypography.bold.copyWith(fontSize: 27)),
            if (error != null) ...[
              const SizedBox(height: 16),
              Text(error),
              TextButton(onPressed: () => _load(), child: const Text('다시 시도')),
            ],
            if (detail != null) ..._reportContent(detail),
            if (detail == null && error == null) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
            ],
          ],
        ),
      ),
    );
  }

  VoidCallback? _timelineAction(ReportTimelineItem event) {
    if (event.aiReportVersion case final version?) {
      return () => _showDetailSheet(
        (_) => AiReportSheet(
          load: () =>
              AiReportApi(widget.client).fetchVersion(widget.reportId, version),
        ),
      );
    }
    final api = ReportSubmissionApi(widget.client);
    if (event.hasOriginalSubmission) {
      return () =>
          _showSubmission('제출 보고서', () => api.fetchOriginal(widget.reportId));
    }
    if (event.infoResponseId case final responseId?) {
      return () =>
          _showSubmission('추가 제출 내용', () => api.fetchResponse(responseId));
    }
    return null;
  }

  void _showSubmission(String title, Future<ReportSubmission> Function() load) {
    _showDetailSheet((_) => ReportSubmissionSheet(title: title, load: load));
  }

  void _showDetailSheet(WidgetBuilder builder) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: builder,
    );
  }

  List<Widget> _reportContent(ReportDetailData detail) {
    final report = detail.report;
    final received = formatReportTimestamp(report.receivedAt);
    final foreground = Theme.of(context).colorScheme.onSurfaceVariant;
    final secondary = AppTypography.regular.copyWith(
      color: foreground,
      fontSize: 13,
    );
    final request = report.hasPendingRequest
        ? _timeline.where((event) => event.type == 'INFO_REQUESTED').lastOrNull
        : null;
    final requestId = request?.infoRequestId;
    final waitingForReply =
        report.hasPendingRequest &&
        (_submittedRequestId == null || requestId != _submittedRequestId);
    final requestMessage =
        request?.detail ?? request?.title ?? '답변을 기다리는 요청이 있어요.';
    final aiMessage = switch (detail.aiStatus) {
      'pending' => 'AI가 보고서를 만드는 중이에요.',
      'failed' => detail.aiError ?? 'AI 보고서를 생성하지 못했어요.',
      'succeeded' => detail.aiSummary,
      _ => null,
    };

    return [
      const SizedBox(height: 6),
      Text(
        '${report.number} · ${received.date} ${received.time}',
        style: secondary,
      ),
      const SizedBox(height: 8),
      if (detail.aiStatus != 'succeeded' &&
          (report.title.trimRight().endsWith('…') ||
              report.title.trimRight().endsWith('...')))
        FutureBuilder<ReportSubmission>(
          future: _originalSubmission,
          builder: (context, snapshot) => Text(
            snapshot.data?.description ?? report.title,
            style: AppTypography.bold.copyWith(fontSize: 17),
          ),
        )
      else
        Text(report.title, style: AppTypography.bold.copyWith(fontSize: 17)),
      const SizedBox(height: 4),
      Text('${report.location} · ${report.status.label}', style: secondary),
      const SizedBox(height: 20),
      if (waitingForReply) ...[
        _DetailSection(
          title: '추가 정보 요청',
          background: AppTheme.paleBlue,
          children: [
            Text(requestMessage, style: secondary),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: '추가 정보 보내기',
                onPressed: requestId == null
                    ? null
                    : () => _openRemoteFollowUp(requestId),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
      ],
      if (aiMessage != null) ...[
        _DetailSection(
          title: detail.aiStatus == 'failed' ? 'AI 보고서 생성 실패' : 'AI 보고서',
          children: [
            if (detail.aiStatus == 'pending') ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
            ],
            Text(aiMessage, style: secondary),
          ],
        ),
        const SizedBox(height: 14),
      ],
      _DetailSection(
        title: '진행 타임라인',
        children: [
          if (_timeline.isEmpty) const Text('아직 진행 기록이 없어요.'),
          for (final (index, event) in _timeline.indexed) ...[
            _TimelineEvent(
              hasPrevious: index > 0,
              hasNext: index < _timeline.length - 1,
              timestamp: formatReportTimestamp(event.at).time,
              title: event.title,
              description: event.detail ?? '',
              onTap: _timelineAction(event),
            ),
          ],
        ],
      ),
    ];
  }
}

class _RemoteFollowUpPage extends StatefulWidget {
  const _RemoteFollowUpPage({required this.reportId, required this.api});

  final String reportId;
  final ReportFollowUpApi api;

  @override
  State<_RemoteFollowUpPage> createState() => _RemoteFollowUpPageState();
}

class _RemoteFollowUpPageState extends State<_RemoteFollowUpPage> {
  late Future<ReportFollowUpRequest> _request = _fetch();

  Future<ReportFollowUpRequest> _fetch() =>
      widget.api.fetchOpenRequest(widget.reportId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ReportFollowUpRequest>(
      future: _request,
      builder: (context, snapshot) {
        final request = snapshot.data;
        if (snapshot.connectionState == ConnectionState.done &&
            request != null) {
          return ReportFollowUpPage(
            request: request,
            sendResponse: widget.api.submit,
          );
        }
        final error = snapshot.connectionState == ConnectionState.done
            ? snapshot.error
            : null;
        return Scaffold(
          appBar: const WorkerAppBar(),
          body: SafeArea(
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: ReportBackButton(),
                ),
                Expanded(
                  child: Center(
                    child: error == null
                        ? const CircularProgressIndicator()
                        : Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  error is ApiException
                                      ? error.message
                                      : '추가 정보 요청을 불러오지 못했어요.',
                                  textAlign: TextAlign.center,
                                ),
                                if (error is! ApiException ||
                                    error.statusCode != 409)
                                  TextButton(
                                    onPressed: () =>
                                        setState(() => _request = _fetch()),
                                    child: const Text('다시 시도'),
                                  ),
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.children,
    this.background = Colors.white,
  });

  final String title;
  final List<Widget> children;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE5EAF1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.bold.copyWith(fontSize: 18)),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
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
            hasNext: request != null || response != null,
            timestamp: receiptTime,
            title: '제보 보고서 제출',
            description: '원본 사진 1장과 상황 설명을 보냈어요.',
          ),
          if (request case final pending?) ...[
            _TimelineEvent(
              hasPrevious: true,
              hasNext: response != null,
              timestamp: formatReportTimestamp(pending.requestedAt).time,
              title: '관리자 추가 정보 요청',
              description: '관리자가 사진이나 추가 설명을 요청했어요.',
            ),
          ],
          if (response case final submitted?) ...[
            _TimelineEvent(
              hasPrevious: true,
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
    this.hasPrevious = false,
    this.hasNext = false,
    this.onTap,
  });

  final String timestamp;
  final String title;
  final String description;
  final bool hasPrevious;
  final bool hasNext;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const dotOffset = 5.0;
    const dotSize = 12.0;
    const lineWidth = 2.0;
    const dotCenter = dotOffset + dotSize / 2;

    final row = Stack(
      children: [
        if (hasPrevious || hasNext)
          Positioned(
            left: (dotSize - lineWidth) / 2,
            top: hasPrevious ? 0 : dotCenter,
            bottom: hasNext ? 0 : null,
            height: hasNext ? null : dotCenter,
            width: lineWidth,
            child: const ColoredBox(color: Color(0xFFDDE4ED)),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: hasNext ? 16 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: dotOffset),
                child: SvgPicture.asset(
                  'assets/images/report_timeline_dot.svg',
                  width: dotSize,
                  height: dotSize,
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
                    if (description.isNotEmpty) const SizedBox(height: 5),
                    if (description.isNotEmpty)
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
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ],
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}
