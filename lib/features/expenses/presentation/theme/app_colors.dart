import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFFCE7F3);
  static const Color warmCream = Color(0xFFF7E9DF);
  static const Color lightCream = Color(0xFFFFF7F0);
  static const Color dustyRose = Color(0xFFEBC7C5);
  static const Color blushPink = Color(0xFFF9A8D4);
  static const Color darkCharcoal = Color(0xFF252020);
  static const Color secondaryText = Color(0xFF817474);
  static const Color white = Color(0xFFFFFFFF);
  static const Color cardShadow = Color(0x14000000);
  static const Color softPink = Color(0xFFFCE7F3);

  static const LinearGradient balanceGradient = LinearGradient(
    colors: <Color>[Color(0xFFF7E9DF), Color(0xFFF3DADA), Color(0xFFEBC7C5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: <Color>[Color(0xFFEBC7C5), Color(0xFFF9A8D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

@immutable
class FiscusPalette extends ThemeExtension<FiscusPalette> {
  const FiscusPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceWarm,
    required this.surfaceTint,
    required this.ink,
    required this.secondaryText,
    required this.border,
    required this.shadow,
    required this.accent,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceWarm;
  final Color surfaceTint;
  final Color ink;
  final Color secondaryText;
  final Color border;
  final Color shadow;
  final Color accent;

  static const FiscusPalette light = FiscusPalette(
    background: Color(0xFFFCE7F3),
    surface: Color(0xFFFFF7F0),
    surfaceAlt: Color(0xFFF7E9DF),
    surfaceWarm: Color(0xFFF4E1D7),
    surfaceTint: Color(0xFFF8DEE8),
    ink: Color(0xFF252020),
    secondaryText: Color(0xFF817474),
    border: Color(0xFFF7E9DF),
    shadow: Color(0x14000000),
    accent: Color(0xFFEBC7C5),
  );

  static const FiscusPalette dark = FiscusPalette(
    background: Color(0xFF1E161B),
    surface: Color(0xFF2B2127),
    surfaceAlt: Color(0xFF3A2D34),
    surfaceWarm: Color(0xFF3A2D34),
    surfaceTint: Color(0xFF3E2833),
    ink: Color(0xFFFFF3EE),
    secondaryText: Color(0xFFC6ADB5),
    border: Color(0xFF4A3842),
    shadow: Color(0x33000000),
    accent: Color(0xFFF9A8D4),
  );

  @override
  FiscusPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceWarm,
    Color? surfaceTint,
    Color? ink,
    Color? secondaryText,
    Color? border,
    Color? shadow,
    Color? accent,
  }) {
    return FiscusPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceWarm: surfaceWarm ?? this.surfaceWarm,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      ink: ink ?? this.ink,
      secondaryText: secondaryText ?? this.secondaryText,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      accent: accent ?? this.accent,
    );
  }

  @override
  FiscusPalette lerp(ThemeExtension<FiscusPalette>? other, double t) {
    if (other is! FiscusPalette) return this;
    return FiscusPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceWarm: Color.lerp(surfaceWarm, other.surfaceWarm, t)!,
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
    );
  }
}

extension FiscusPaletteContext on BuildContext {
  FiscusPalette get palette =>
      Theme.of(this).extension<FiscusPalette>() ?? FiscusPalette.light;
}
