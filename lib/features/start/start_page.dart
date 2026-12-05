import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '현장 안전 제보',
                  style: AppTypography.bold.copyWith(
                    fontSize: 27,
                    height: 1,
                    letterSpacing: 0,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  '현장의 이상 상황을 사진으로 제보하세요.',
                  style: AppTypography.regular.copyWith(
                    fontSize: 13,
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: 24),
                  const _WidgetPreview(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WidgetPreview extends StatelessWidget {
  const _WidgetPreview();

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: '비밀번호',
            hintText: '비밀번호를 입력하세요',
            obscureText: true,
            validator: (value) =>
                value == null || value.isEmpty ? '비밀번호를 입력해 주세요.' : null,
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) => AppButton(
              label: '입력 확인',
              onPressed: () {
                if (Form.of(context).validate()) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('입력값을 확인했어요.')));
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Builder(
            builder: (context) => AppButton(
              label: '입력 초기화',
              variant: AppButtonVariant.secondary,
              onPressed: () => Form.of(context).reset(),
            ),
          ),
          const SizedBox(height: 8),
          const AppButton(label: '처리 중', isLoading: true, onPressed: null),
          const SizedBox(height: 8),
          const AppButton(label: '비활성', onPressed: null),
        ],
      ),
    );
  }
}
