import 'package:flutter/material.dart';

abstract final class AppColors {
  static const navy = Color(0xFF18334F);
  static const navyAccent = Color(0xFF244E73);
  static const mediumBlue = Color(0xFF5E8FB5);
  static const powderBlue = Color(0xFFE8EFF6);
  static const background = Color(0xFFE9EEF5);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF7F9FD);
  static const text = Color(0xFF17212B);
  static const textMuted = Color(0xFF687582);
  static const border = Color(0xFFDCE4EC);
  static const inputBorder = Color(0xFF8296AB);
  static const danger = Color(0xFFB64B55);
  static const warning = Color(0xFFC07A2B);
  static const success = Color(0xFF3F6F96);
  static const progressStart = Color(0xFF18334F);
  static const progressMiddle = Color(0xFF3F6F96);
  static const progressEnd = Color(0xFF6EA5D0);
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadii {
  static const sm = 12.0;
  static const md = 18.0;
  static const lg = 26.0;
  static const pill = 999.0;
}

abstract final class AppShadows {
  static const soft = [
    BoxShadow(color: Color(0x1218334F), blurRadius: 24, offset: Offset(0, 10)),
  ];
}
