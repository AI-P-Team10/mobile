import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/splash_page.dart';

class SafetyReportApp extends StatelessWidget {
  const SafetyReportApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '세이프로그',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SplashPage(),
    );
  }
}
