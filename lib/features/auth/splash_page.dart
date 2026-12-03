import 'dart:async';

import 'package:flutter/material.dart';

import 'demo_auth.dart';
import 'login_page.dart';
import 'worker_home_placeholder.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final Timer _transition;

  @override
  void initState() {
    super.initState();
    _transition = Timer(const Duration(milliseconds: 800), () async {
      final signedIn = await DemoAuth.restoreSession();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              signedIn ? const WorkerHomePlaceholder() : const LoginPage(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _transition.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Image.asset(
            'assets/images/safelog_wordmark.png',
            width: 149,
            semanticLabel: '세이프로그',
          ),
        ),
      ),
    );
  }
}
