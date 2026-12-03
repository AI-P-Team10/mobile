import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DemoAuth {
  static const _sessionKey = 'demo_worker_signed_in';

  static Future<bool> restoreSession() async {
    if (!kDebugMode) return false;
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool(_sessionKey) ?? false;
    } on Exception {
      return false;
    }
  }

  static Future<String?> signIn(String email, String password) async {
    if (!kDebugMode) return '로그인 서비스가 아직 연결되지 않았습니다.';
    if (email.toLowerCase() != 'worker@example.com' || password != 'demo1234') {
      return '이메일 또는 비밀번호를 확인해 주세요.';
    }

    try {
      final preferences = await SharedPreferences.getInstance();
      if (await preferences.setBool(_sessionKey, true)) return null;
    } on Exception {
      return '로그인 상태를 저장하지 못했습니다. 다시 시도해 주세요.';
    }
    return '로그인 상태를 저장하지 못했습니다. 다시 시도해 주세요.';
  }

  static Future<bool> signOut() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return await preferences.remove(_sessionKey);
    } on Exception {
      return false;
    }
  }
}
