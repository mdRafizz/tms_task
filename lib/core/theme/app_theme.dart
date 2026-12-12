import 'package:flutter/material.dart';

class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.radius = 16,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double radius;

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? radius,
  }) => AppSpacing(
    xs: xs ?? this.xs,
    sm: sm ?? this.sm,
    md: md ?? this.md,
    lg: lg ?? this.lg,
    xl: xl ?? this.xl,
    radius: radius ?? this.radius,
  );

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) =>
      other is AppSpacing && t >= 0.5 ? other : this;
}

extension SpacingContext on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
}

abstract final class AppTheme {
  static const _primary = Color(0xFF0891B2);
  static const _tint = Color(0xFFE6F6FA);
  static const _ink = Color(0xFF0F2530);
  static const _danger = Color(0xFFE5484D);

  static ThemeData light() => _build(
    ColorScheme.fromSeed(seedColor: _primary).copyWith(
      primary: _primary,
      onPrimary: Colors.white,
      primaryContainer: _tint,
      onPrimaryContainer: _ink,
      onSurface: _ink,
      error: _danger,
    ),
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF38BDD9),
      onPrimary: const Color(0xFF00252E),
      primaryContainer: const Color(0xFF0F3A47),
      onPrimaryContainer: _tint,
      error: const Color(0xFFFF7A7F),
    ),
  );

  static ThemeData _build(ColorScheme scheme) => ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(color: scheme.onInverseSurface),
      actionTextColor: const Color(0xFFFFB84D),
    ),
    extensions: const [AppSpacing()],
  );
}
