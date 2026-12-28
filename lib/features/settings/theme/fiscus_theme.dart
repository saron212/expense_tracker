import 'package:flutter/material.dart';

import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';

ThemeData buildFiscusLightTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.dustyRose,
    brightness: Brightness.light,
    primary: AppColors.darkCharcoal,
    secondary: AppColors.dustyRose,
    surface: AppColors.lightCream,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    extensions: const <ThemeExtension<dynamic>>[FiscusPalette.light],
    scaffoldBackgroundColor: AppColors.background,
    dividerColor: const Color(0xFFF1E4DC),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.darkCharcoal,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.lightCream,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.lightCream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.lightCream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightCream,
      labelStyle: const TextStyle(color: AppColors.secondaryText),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.dustyRose),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE8D8D4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.darkCharcoal, width: 1.2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkCharcoal,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.darkCharcoal,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

ThemeData buildFiscusDarkTheme() {
  const background = Color(0xFF1E161B);
  const surface = Color(0xFF2B2127);
  const surfaceAlt = Color(0xFF3A2D34);
  const ink = Color(0xFFFFF3EE);
  const secondary = Color(0xFFC6ADB5);
  const pink = Color(0xFFF9A8D4);
  const rose = Color(0xFFEBC7C5);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: pink,
    brightness: Brightness.dark,
    primary: pink,
    onPrimary: const Color(0xFF2A1B24),
    secondary: rose,
    onSecondary: const Color(0xFF2A1B24),
    surface: surface,
    onSurface: ink,
    surfaceContainerHighest: surfaceAlt,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    extensions: const <ThemeExtension<dynamic>>[FiscusPalette.dark],
    scaffoldBackgroundColor: background,
    dividerColor: const Color(0xFF4A3842),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: ink),
      bodyMedium: TextStyle(color: ink),
      bodySmall: TextStyle(color: secondary),
      titleLarge: TextStyle(color: ink),
      titleMedium: TextStyle(color: ink),
      titleSmall: TextStyle(color: secondary),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: ink,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: ink),
      titleTextStyle: TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    iconTheme: const IconThemeData(color: ink),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF4A3842)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      titleTextStyle: const TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w700),
      contentTextStyle: const TextStyle(color: secondary, fontSize: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surface,
      modalBackgroundColor: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: ink,
      textColor: ink,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return pink;
        return secondary;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return pink.withValues(alpha: 0.35);
        return surfaceAlt;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return pink.withValues(alpha: 0.6);
        return const Color(0xFF4A3842);
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceAlt,
      hintStyle: const TextStyle(color: secondary),
      labelStyle: const TextStyle(color: secondary),
      floatingLabelStyle: const TextStyle(color: pink),
      prefixIconColor: pink,
      prefixStyle: const TextStyle(color: ink, fontWeight: FontWeight.w600),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF4A3842)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF4A3842)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: pink, width: 1.4),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: pink,
        foregroundColor: const Color(0xFF2A1B24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: pink),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: surfaceAlt,
      contentTextStyle: const TextStyle(color: ink),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
