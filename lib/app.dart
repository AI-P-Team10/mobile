import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/start/start_page.dart';

class SafetyReportApp extends StatelessWidget {
  const SafetyReportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safety Report',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const StartPage(),
    );
  }
}
