import 'package:flutter/material.dart';

import '../../core/widgets/worker_app_bar.dart';
import 'report_back_button.dart';

class ReportFollowUpPage extends StatelessWidget {
  const ReportFollowUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: WorkerAppBar(),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Align(alignment: Alignment.topLeft, child: ReportBackButton()),
        ),
      ),
    );
  }
}
