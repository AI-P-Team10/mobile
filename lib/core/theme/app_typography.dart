import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const fontFamily = 'Noto Sans KR';
  static const bold = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w700,
  );
  static const regular = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
  );
}
