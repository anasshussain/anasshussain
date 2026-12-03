import 'package:flutter/material.dart';

abstract final class AppColors {
  static const paper = Color(0xFFFAFAF9);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0B0B0C);
  static const muted = Color(0xFF63636B);
  static const line = Color(0x14000000);
  static const soft = Color(0xFFF1F1F0);
  static const crimson = Color(0xFFDA3750);
  static const orange = Color(0xFFE8640C);
  static const yellow = Color(0xFFFFE23D);

  static const night = Color(0xFF0B0B0C);
  static const sheet = Color(0xFF181819);
  static const field = Color(0xFF212122);
  static const nightLine = Color(0x1FFFFFFF);
  static const nightMuted = Color(0xFFA1A1A8);
}

abstract final class AppText {
  static const family = 'Inter';
  static const headline = 'Bricolage';
  static const condensed = 'Barlow';

  static TextStyle display(double size, {Color color = AppColors.ink}) =>
      TextStyle(
        fontFamily: headline,
        fontSize: size,
        height: 1.04,
        fontWeight: FontWeight.w700,
        letterSpacing: -size * 0.03,
        color: color,
      );

  static TextStyle body(
    double size, {
    Color color = AppColors.muted,
    FontWeight weight = FontWeight.w400,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: 1.6,
    fontWeight: weight,
    color: color,
  );

  static TextStyle eyebrow({Color color = AppColors.muted}) => TextStyle(
    fontFamily: family,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 2.6,
    color: color,
  );
}

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: AppText.family,
  scaffoldBackgroundColor: AppColors.paper,
  colorScheme: const ColorScheme.light(
    primary: AppColors.ink,
    surface: AppColors.paper,
  ),
  splashFactory: NoSplash.splashFactory,
);

ThemeData buildDialogTheme() {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: color),
  );
  const error = Color(0xFFFF8A80);
  return ThemeData(
    useMaterial3: true,
    fontFamily: AppText.family,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.white,
      surface: AppColors.sheet,
      error: error,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      enabledBorder: border(AppColors.nightLine),
      focusedBorder: border(AppColors.white),
      errorBorder: border(error),
      focusedErrorBorder: border(error),
    ),
  );
}
