import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/config/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/worker_app_bar.dart';
import '../reports/my_reports_page.dart';
import '../reports/report_create_page.dart';
import '../reports/report_detail_page.dart';
import '../reports/report_follow_up_request.dart';
import '../reports/report_list_api.dart';
import '../reports/report_list_entry.dart';
import '../reports/report_review_page.dart';
import '../reports/report_submit_api.dart';
import '../reports/submitted_report.dart';
import '../worker_home/worker_home_api.dart';
import '../worker_home/worker_home_page.dart';
import 'auth_api.dart';
import 'auth_session_store.dart';
import 'auth_tokens.dart';
import 'demo_auth.dart';
import 'login_page.dart';
import 'profile_page.dart';

class WorkerShell extends StatefulWidget {
  const WorkerShell({super.key, this.tokens});

  final AuthTokens? tokens;

  @override
  State<WorkerShell> createState() => _WorkerShellState();
}

class _WorkerShellState extends State<WorkerShell> {
  var _selectedTab = 0;
  final _submittedReports = <SubmittedReport>[];
  final _followUpRequests = <String, ReportFollowUpRequest>{};
  final _followUpResponses = <String, ReportFollowUpResponse>{};

  List<ReportListEntry> _remoteEntries = const [];
  bool _loadingReports = false;
  String? _reportError;
  WorkerHomeSummary? _homeSummary;
  bool _loadingHomeSummary = false;
  String? _homeSummaryError;
  bool _endingSession = false;

  late AuthTokens? _tokens = widget.tokens;
  Future<String?>? _refreshInFlight;

  late final ApiClient? _apiClient = _createApiClient();

  ApiClient? _createApiClient() {
    final baseUri = ApiConfig.baseUri;
    if (baseUri == null) return null;
    return ApiClient(
      baseUri: baseUri,
      currentAccessToken: () => _endingSession ? null : _tokens?.accessToken,
      refreshAccessToken: _refreshAccessToken,
    );
  }

  Future<String?> _refreshAccessToken(String rejectedToken) async {
    if (!mounted || _endingSession) return null;
    final pending = _refreshInFlight;
    if (pending != null) return pending;
    final tokens = _tokens;
    if (tokens == null) return null;
    if (rejectedToken != tokens.accessToken) return tokens.accessToken;
    final refreshToken = tokens.refreshToken;
    if (refreshToken == null) {
      await _endSession(expired: true);
      return null;
    }

    final refresh = _rotateTokens(_apiClient!.baseUri, refreshToken);
    _refreshInFlight = refresh;
    try {
      return await refresh;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<String?> _rotateTokens(Uri baseUri, String refreshToken) async {
    final AuthTokens updated;
    try {
      updated = await AuthApi(ApiClient(baseUri: baseUri))
          .refresh(refreshToken);
    } on ApiException catch (error) {
      if (error.statusCode != 401) rethrow;
      await _endSession(expired: true);
      return null;
    }

    _tokens = updated;
    try {
      await AuthSessionStore(baseUri).save(updated);
    } on Exception {
      throw const ApiException('갱신된 로그인 상태를 저장하지 못했어요.');
    }
    return mounted && !_endingSession ? updated.accessToken : null;
  }

  Future<bool> _endSession({bool expired = false}) async {
    if (!mounted || _endingSession) return false;
    _endingSession = true;

    if (!expired) {
      try {
        await _refreshInFlight;
      } on ApiException {
        // Continue signing out even if the pending refresh failed.
      }
    }
    final baseUri = _apiClient?.baseUri;
    final store = baseUri == null ? null : AuthSessionStore(baseUri);
    var cleared = false;
    try {
      if (store == null) {
        cleared = await DemoAuth.signOut();
      } else {
        await store.clear();
        cleared = true;
      }
    } on Exception {
      // Storage can fail independently of server logout.
    }
    if (!cleared && !expired) {
      _endingSession = false;
      return false;
    }

    final tokens = _tokens;
    _tokens = null;
    if (!expired && baseUri != null && tokens != null) {
      final refreshToken = tokens.refreshToken;
      final logoutClient = ApiClient(
        baseUri: baseUri,
        accessToken: tokens.accessToken,
        refreshAccessToken: refreshToken == null
            ? null
            : (_) async {
                final updated = await AuthApi(
                  ApiClient(
                    baseUri: baseUri,
                    timeout: const Duration(seconds: 5),
                  ),
                ).refresh(refreshToken);
                return updated.accessToken;
              },
        timeout: const Duration(seconds: 5),
      );
      try {
        await AuthApi(logoutClient).signOut();
      } on ApiException {
        // The local token is already cleared.
      }
    }

    if (!mounted) return true;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
    if (expired) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('로그인 세션이 만료됐어요. 다시 로그인해 주세요.')),
        );
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    if (_loadingReports) return;
    try {
      final client = _apiClient;
      if (client == null) return;
      setState(() {
        _loadingReports = true;
        _reportError = null;
      });
      if (!_loadingHomeSummary) unawaited(_loadHomeSummary(client));
      await _loadReportList(client);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _reportError = error.message);
    } on FormatException {
      if (!mounted) return;
      setState(() => _reportError = 'API 서버 주소 설정을 확인해 주세요.');
    } finally {
      if (mounted && _loadingReports) {
        setState(() => _loadingReports = false);
      }
    }
  }

  Future<void> _loadReportList(ApiClient client) async {
    final entries = await ReportListApi(client).fetchAll();
    if (mounted) setState(() => _remoteEntries = entries);
  }

  Future<void> _loadHomeSummary(ApiClient client) async {
    setState(() {
      _loadingHomeSummary = true;
      _homeSummaryError = null;
    });
    try {
      final summary = await WorkerHomeApi(client).fetchSummary();
      if (mounted) setState(() => _homeSummary = summary);
    } on ApiException catch (error) {
      if (mounted) setState(() => _homeSummaryError = error.message);
    } finally {
      if (mounted) setState(() => _loadingHomeSummary = false);
    }
  }

  void _recordSubmission(SubmittedReport report) {
    if (!mounted || _apiClient != null) return;
    setState(() {
      if (_submittedReports.isEmpty) {
        _followUpRequests[report.number] = ReportFollowUpRequest(
          message: '관리자가 입력한 추가 요청 내용이 여기에 표시됩니다.',
          requestedAt: DateTime.now(),
        );
      }
      _submittedReports.insert(0, report);
    });
  }

  Future<void> _createReport() async {
    final client = _apiClient;
    final submission = client == null ? null : ReportSubmitApi(client);
    final destination = await Navigator.of(context).push<ReportDestination>(
      MaterialPageRoute(
        builder: (_) => ReportCreatePage(
          onSubmitted: _recordSubmission,
          sendReport: submission?.submit,
        ),
      ),
    );
    if (!mounted || destination == null) return;
    setState(
      () => _selectedTab = destination == ReportDestination.myReports ? 1 : 0,
    );
    if (submission != null) await _loadReports();
  }

  Future<void> _openReport(ReportListEntry entry) async {
    final index = _submittedReports.indexWhere(
      (report) => report.number == entry.number,
    );
    if (index < 0) {
      final client = _apiClient!;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => ApiReportDetailPage(
            reportId: entry.number,
            client: client,
            onFollowUpSubmitted: () => unawaited(_loadReports()),
          ),
        ),
      );
      if (mounted && !_endingSession) {
        try {
          await _loadReportList(client);
        } on ApiException catch (error) {
          if (mounted && !_endingSession) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error.message)));
          }
        }
      }
      return;
    }
    final report = _submittedReports[index];
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ReportDetailPage(
          report: report,
          status: entry.status,
          pendingRequest: _followUpRequests[entry.number],
          followUpResponse: _followUpResponses[entry.number],
          onFollowUpSubmitted: (response) {
            if (!mounted) return;
            setState(() => _followUpResponses[entry.number] = response);
          },
        ),
      ),
    );
  }

  ReportListEntry _listEntry(SubmittedReport report) {
    final hasRequest = _followUpRequests.containsKey(report.number);
    final hasPendingRequest =
        hasRequest && !_followUpResponses.containsKey(report.number);
    return ReportListEntry(
      number: report.number,
      title: report.description.split('\n').first,
      location: report.locationAndEquipment,
      receivedAt: report.receivedAt,
      status: hasRequest
          ? ReportListStatus.inProgress
          : ReportListStatus.unreviewed,
      hasPendingRequest: hasPendingRequest,
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = [
      ..._remoteEntries,
      for (final report in _submittedReports) _listEntry(report),
    ]..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));

    final error =
        _reportError ?? (_selectedTab == 0 ? _homeSummaryError : null);

    return Scaffold(
      appBar: const WorkerAppBar(),
      body: SafeArea(
        child: switch (_selectedTab) {
          2 => ProfilePage(client: _apiClient, onSignOut: _endSession),
          _
              when _loadingReports ||
                  (_selectedTab == 0 && _loadingHomeSummary) =>
            const Center(child: CircularProgressIndicator()),
          _ when error != null => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: _loadReports,
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            ),
          ),
          1 => MyReportsPage(
            entries: entries,
            onCreateReport: _createReport,
            onOpenReport: _openReport,
          ),
          _ => WorkerHomePage(
            entries: entries,
            summary: _homeSummary,
            onCreateReport: _createReport,
            onOpenReport: _openReport,
          ),
        },
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            for (final (index, label) in ['홈', '내 제보', '내 정보'].indexed)
              Expanded(
                child: Semantics(
                  selected: _selectedTab == index,
                  child: TextButton(
                    onPressed: () => setState(() => _selectedTab = index),
                    style: TextButton.styleFrom(
                      foregroundColor: _selectedTab == index
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                      backgroundColor: _selectedTab == index
                          ? const Color(0xFFEBF2FF)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: Text(label),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
