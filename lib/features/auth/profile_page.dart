import 'package:flutter/material.dart';

import '../../core/widgets/app_button.dart';
import 'demo_auth.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final signedOut = await DemoAuth.signOut();

    if (signedOut && navigator.mounted) {
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        (_) => false,
      );
      return;
    }
    if (!mounted) return;
    setState(() => _isSigningOut = false);
    messenger.showSnackBar(
      const SnackBar(content: Text('로그아웃하지 못했습니다. 다시 시도해 주세요.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accountDetailStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 12,
    );
    final contactStyle = theme.textTheme.bodyMedium?.copyWith(
      color: const Color(0xFF333D4B),
    );
    const buttonLabelStyle = WidgetStatePropertyAll(
      TextStyle(
        fontFamily: 'Noto Sans KR',
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
    const borderColor = Color(0xFFE6EAF0);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('내 정보', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text('계정 정보를 확인하세요.', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 20),
        Container(
          constraints: const BoxConstraints(minHeight: 98),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '김현장',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text('생산팀 / A 사업장', style: accountDetailStyle),
              Text('작업자', style: accountDetailStyle),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('연락처', style: contactStyle?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Container(
          alignment: Alignment.centerLeft,
          constraints: const BoxConstraints(minHeight: 39),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text('010-0000-0000', style: contactStyle),
        ),
        const SizedBox(height: 72),
        const AppButton(
          label: '변경사항 저장',
          onPressed: null,
          style: ButtonStyle(textStyle: buttonLabelStyle),
        ),
        const SizedBox(height: 12),
        AppButton(
          label: '로그아웃',
          onPressed: _signOut,
          variant: AppButtonVariant.secondary,
          isLoading: _isSigningOut,
          style: const ButtonStyle(
            textStyle: buttonLabelStyle,
            backgroundColor: WidgetStatePropertyAll(Color(0xFFEDF4FF)),
            foregroundColor: WidgetStatePropertyAll(Color(0xFF1B64DA)),
          ),
        ),
      ],
    );
  }
}
