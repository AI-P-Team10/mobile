import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.style,
    this.textStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final ButtonStyle? style;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ButtonStyle(
      textStyle: WidgetStatePropertyAll(
        textStyle ?? AppTypography.bold.copyWith(fontSize: 14),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(0, 46)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
    ).merge(style);
    final action = isLoading ? null : onPressed;
    final child = isLoading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: '처리 중',
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(label)),
            ],
          )
        : Text(label);

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: action,
        style: buttonStyle,
        child: child,
      ),
      AppButtonVariant.secondary => FilledButton.tonal(
        onPressed: action,
        style: buttonStyle,
        child: child,
      ),
    };
  }
}
