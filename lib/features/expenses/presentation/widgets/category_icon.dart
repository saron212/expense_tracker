import 'package:flutter/material.dart';

import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';

class CategoryIcon extends StatelessWidget {
  final String category;
  final String? title;
  final double size;

  const CategoryIcon({
    super.key,
    required this.category,
    this.title,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(title ?? category, category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(style.icon, color: style.foreground, size: size * 0.48),
    );
  }

  _CategoryStyle _styleFor(String title, String category) {
    final lower = title.toLowerCase();
    if (lower.contains('spotify')) {
      return const _CategoryStyle(
        icon: Icons.music_note_rounded,
        background: Color(0xFFE6F7EC),
        foreground: Color(0xFF1DB954),
      );
    }
    if (lower.contains('chatgpt') || lower.contains('openai')) {
      return const _CategoryStyle(
        icon: Icons.auto_awesome_rounded,
        background: Color(0xFFEAEAEA),
        foreground: Color(0xFF252020),
      );
    }
    if (lower.contains('gemini') || lower.contains('google')) {
      return const _CategoryStyle(
        icon: Icons.blur_on_rounded,
        background: Color(0xFFE8F0FE),
        foreground: Color(0xFF5B7BD5),
      );
    }
    if (lower.contains('netflix')) {
      return const _CategoryStyle(
        icon: Icons.movie_creation_rounded,
        background: Color(0xFFFDE8E8),
        foreground: Color(0xFFE50914),
      );
    }
    if (lower.contains('amazon')) {
      return const _CategoryStyle(
        icon: Icons.shopping_cart_rounded,
        background: Color(0xFFFFF3E0),
        foreground: Color(0xFFEA8C00),
      );
    }

    switch (category) {
      case 'Food':
        return const _CategoryStyle(
          icon: Icons.restaurant_rounded,
          background: Color(0xFFFFF1E8),
          foreground: Color(0xFFD97757),
        );
      case 'Transport':
        return const _CategoryStyle(
          icon: Icons.directions_car_rounded,
          background: Color(0xFFF0EAFF),
          foreground: Color(0xFF7C6BC4),
        );
      case 'Shopping':
        return const _CategoryStyle(
          icon: Icons.shopping_bag_rounded,
          background: Color(0xFFFCEEEF),
          foreground: Color(0xFFD16C8F),
        );
      case 'Bills':
        return const _CategoryStyle(
          icon: Icons.receipt_long_rounded,
          background: Color(0xFFF7E9DF),
          foreground: Color(0xFF8B5E5A),
        );
      case 'Entertainment':
        return const _CategoryStyle(
          icon: Icons.movie_filter_rounded,
          background: Color(0xFFF3E8F7),
          foreground: Color(0xFF9A6AA8),
        );
      case 'Health':
        return const _CategoryStyle(
          icon: Icons.favorite_rounded,
          background: Color(0xFFFBEAEA),
          foreground: Color(0xFFD06A6A),
        );
      default:
        return const _CategoryStyle(
          icon: Icons.account_balance_wallet_rounded,
          background: AppColors.warmCream,
          foreground: AppColors.darkCharcoal,
        );
    }
  }
}

class _CategoryStyle {
  final IconData icon;
  final Color background;
  final Color foreground;

  const _CategoryStyle({
    required this.icon,
    required this.background,
    required this.foreground,
  });
}
