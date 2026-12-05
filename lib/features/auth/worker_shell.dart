import 'package:flutter/material.dart';

import '../../core/widgets/worker_app_bar.dart';
import '../reports/my_reports_page.dart';
import '../reports/report_create_page.dart';
import '../reports/report_review_page.dart';
import '../reports/submitted_report.dart';
import '../worker_home/worker_home_page.dart';
import 'profile_page.dart';

class WorkerShell extends StatefulWidget {
  const WorkerShell({super.key});

  @override
  State<WorkerShell> createState() => _WorkerShellState();
}

class _WorkerShellState extends State<WorkerShell> {
  var _selectedTab = 0;
  final _submittedReports = <SubmittedReport>[];

  void _recordSubmission(SubmittedReport report) {
    if (!mounted) return;
    setState(() => _submittedReports.insert(0, report));
  }

  Future<void> _createReport() async {
    final destination = await Navigator.of(context).push<ReportDestination>(
      MaterialPageRoute(
        builder: (_) => ReportCreatePage(onSubmitted: _recordSubmission),
      ),
    );
    if (!mounted || destination == null) return;
    setState(
      () => _selectedTab = destination == ReportDestination.myReports ? 1 : 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WorkerAppBar(),
      body: SafeArea(
        child: switch (_selectedTab) {
          2 => const ProfilePage(),
          1 => MyReportsPage(
            entries: [
              for (final report in _submittedReports)
                ReportListEntry(
                  title: report.description.split('\n').first,
                  location: report.locationAndEquipment,
                  receivedAt: report.receivedAt,
                  status: ReportListStatus.unreviewed,
                ),
            ],
            onCreateReport: _createReport,
          ),
          _ => WorkerHomePage(onCreateReport: _createReport),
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
