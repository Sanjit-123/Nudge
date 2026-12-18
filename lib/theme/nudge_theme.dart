import 'package:flutter/material.dart';

class NudgeColors {
  const NudgeColors({
    required this.bg,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkMuted,
    required this.border,
    required this.coral,
    required this.lime,
    required this.butter,
    required this.blobBody,
    required this.blobHighlight,
  });

  final Color bg;
  final Color surface;
  final Color surfaceMuted;
  final Color ink;
  final Color inkMuted;
  final Color border;
  final Color coral;
  final Color lime;
  final Color butter;
  final Color blobBody;
  final Color blobHighlight;

  static const light = NudgeColors(
    bg: Color(0xFFF6F5F0),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFECEAE2),
    ink: Color(0xFF17171A),
    inkMuted: Color(0xFF6B6A65),
    border: Color(0xFF1E1E22),
    coral: Color(0xFFFF5A36),
    lime: Color(0xFFBDF24A),
    butter: Color(0xFFFFE566),
    blobBody: Color(0xFF1A1A1F),
    blobHighlight: Color(0xFF2E2E36),
  );

  static const dark = NudgeColors(
    bg: Color(0xFF101114),
    surface: Color(0xFF1A1C21),
    surfaceMuted: Color(0xFF252830),
    ink: Color(0xFFF4F3EE),
    inkMuted: Color(0xFF9C9B94),
    border: Color(0xFF3A3D47),
    coral: Color(0xFFFF6B4A),
    lime: Color(0xFFC6F658),
    butter: Color(0xFFFFE566),
    blobBody: Color(0xFFF4F3EE),
    blobHighlight: Color(0xFFFFFFFF),
  );
}

class NudgeTheme {
  static ThemeData build(bool isDark) {
    final c = isDark ? NudgeColors.dark : NudgeColors.light;
    final base = isDark ? ThemeData.dark() : ThemeData.light();

    return base.copyWith(
      scaffoldBackgroundColor: c.bg,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: c.ink,
        onPrimary: c.bg,
        secondary: c.coral,
        onSecondary: Colors.white,
        error: c.coral,
        onError: Colors.white,
        surface: c.surface,
        onSurface: c.ink,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: c.ink,
        displayColor: c.ink,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}

extension NudgeContextColors on BuildContext {
  NudgeColors get nudgeColors =>
      Theme.of(this).brightness == Brightness.dark
          ? NudgeColors.dark
          : NudgeColors.light;
}
