import 'package:flutter/material.dart';

import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final itemChildren = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      itemChildren.add(children[i]);
      if (i != children.length - 1) {
        itemChildren.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: 64,
            endIndent: 16,
            color: palette.border,
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: palette.secondaryText,
            ),
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
            child: Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: palette.secondaryText,
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: palette.shadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: Column(children: itemChildren),
          ),
        ),
      ],
    );
  }
}

class SettingsIconBadge extends StatelessWidget {
  const SettingsIconBadge({
    super.key,
    required this.icon,
    this.color = AppColors.dustyRose,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.palette.ink == AppColors.darkCharcoal ? 0.22 : 0.16),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, size: 21, color: context.palette.ink),
    );
  }
}
