import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/config/api_config.dart';
import 'auth_session_store.dart';
import 'auth_tokens.dart';
import 'demo_auth.dart';
import 'login_page.dart';
import 'worker_shell.dart';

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
      AuthTokens? tokens;
      var signedIn = false;
      try {
        final baseUri = ApiConfig.baseUri;
        if (baseUri == null) {
          signedIn = await DemoAuth.restoreSession();
        } else {
          tokens = await AuthSessionStore(baseUri).restore();
          signedIn = tokens != null;
        }
      } on Exception {
        // An unavailable store or invalid configuration starts at login.
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              signedIn ? WorkerShell(tokens: tokens) : const LoginPage(),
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
