import 'package:flutter/material.dart';

import '../../core/config/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/worker_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';

import 'auth_api.dart';
import 'auth_session_store.dart';
import 'auth_tokens.dart';
import 'demo_auth.dart';
import 'worker_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static final _emailFormat = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    AuthTokens? tokens;
    String? error;
    try {
      if (ApiConfig.hasServer) {
        final client = ApiClient.fromConfig();
        tokens = await AuthApi(client).signIn(email, password);
        await AuthSessionStore(client.baseUri).save(tokens);
      } else {
        error = await DemoAuth.signIn(email, password);
      }
    } on ApiException catch (exception) {
      error = exception.message;
    } on FormatException {
      error = 'API 서버 주소 설정을 확인해 주세요.';
    } on Exception {
      error = '로그인 상태를 저장하지 못했어요. 다시 시도해 주세요.';
    }
    if (!mounted) return;

    if (error != null) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => WorkerShell(tokens: tokens)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const WorkerAppBar(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '로그인',
                  style: AppTypography.bold.copyWith(
                    fontSize: 27,
                    height: 1,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '부여받은 계정으로 로그인하세요.',
                  style: AppTypography.regular.copyWith(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  label: '이메일',
                  controller: _emailController,
                  labelAbove: true,
                  compact: true,
                  hintText: '이메일을 입력하세요',
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return '이메일을 입력해 주세요.';
                    if (!_emailFormat.hasMatch(email)) {
                      return '이메일 형식을 확인해 주세요.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: '비밀번호',
                  controller: _passwordController,
                  labelAbove: true,
                  compact: true,
                  hintText: '비밀번호를 입력하세요',
                  obscureText: true,
                  validator: (value) =>
                      value == null || value.isEmpty ? '비밀번호를 입력해 주세요.' : null,
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: '로그인',
                  onPressed: _submit,
                  isLoading: _isSubmitting,
                  style: const ButtonStyle(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(height: 20),
                ConstrainedBox(
                  key: const ValueKey('login_access_notice'),
                  constraints: const BoxConstraints(minHeight: 78),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF2FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '권한 안내',
                            style: AppTypography.bold.copyWith(
                              letterSpacing: 0,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '계정과 비밀번호는 담당자에게 문의하세요.',
                            style: AppTypography.regular.copyWith(
                              fontSize: 13,
                              color: theme.colorScheme.onSurfaceVariant,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '로그인에 문제가 있나요? 관리자에게 문의',
                  style: AppTypography.regular.copyWith(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
