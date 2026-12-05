import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

class WorkerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const WorkerAppBar({super.key});

  static const double _logoInset = 20;
  static const double _logoHeight = 22;
  static const double _logoFontSize = 16;

  @override
  Size get preferredSize => const Size.fromHeight(_logoHeight + 2 * _logoInset);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: preferredSize.height,
      titleSpacing: _logoInset,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/safelog_monogram.png',
            width: 21,
            height: 19,
            cacheWidth: 84,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 4),
          Text(
            '세이프로그',
            style: AppTypography.bold.copyWith(
              color: const Color(0xFF03236D),

              fontSize: _logoFontSize,
              height: _logoHeight / _logoFontSize,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Center(
            child: Text(
              '작업자',
              style: AppTypography.regular.copyWith(
                fontSize: 13,
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
