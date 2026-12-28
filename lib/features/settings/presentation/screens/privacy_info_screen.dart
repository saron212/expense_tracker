import 'package:flutter/material.dart';

import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/settings/presentation/widgets/settings_section.dart';

class PrivacyInfoScreen extends StatelessWidget {
  const PrivacyInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = const [
      (
        Icons.storage_rounded,
        'Stored in memory only',
        'Expenses, income, budgets, savings goals, and your preferences live only in memory while the app is running.',
      ),
      (
        Icons.cloud_off_rounded,
        'No backend or cloud account',
        'Expense Tracker does not connect to an account, cloud database, or remote server. Nothing you enter is uploaded or synced.',
      ),
      (
        Icons.restart_alt_rounded,
        'Restarting resets data',
        'Closing or hot-restarting the app clears in-memory entries and returns settings to their defaults.',
      ),
      (
        Icons.notifications_off_outlined,
        'Notifications are preferences',
        'Notification switches only remember your choices for this session. They do not schedule or deliver notifications.',
      ),
    ];

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Privacy',
          style: TextStyle(color: palette.ink, fontWeight: FontWeight.w700),
        ),
        iconTheme: IconThemeData(color: palette.ink),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.balanceGradient,
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lock_outline_rounded, color: AppColors.darkCharcoal, size: 30),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Everything stays on this device session. Nothing is sent to a server.',
                      style: TextStyle(
                        color: AppColors.darkCharcoal,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SettingsSection(
              title: 'How your data is handled',
              children: [
                for (final item in items)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: SettingsIconBadge(icon: item.$1),
                    title: Text(
                      item.$2,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: palette.ink,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        item.$3,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: palette.secondaryText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
