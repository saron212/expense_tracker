import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/settings/models/app_currency.dart';
import 'package:expense_tracker/features/settings/presentation/screens/app_info_screen.dart';
import 'package:expense_tracker/features/settings/presentation/screens/edit_profile_screen.dart';
import 'package:expense_tracker/features/settings/presentation/screens/privacy_info_screen.dart';
import 'package:expense_tracker/features/settings/presentation/widgets/settings_section.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _openEditProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
    );
  }

  void _openPrivacy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacyInfoScreen()),
    );
  }

  void _openAppInfo(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AppInfoScreen()),
    );
  }

  Future<void> _openCurrencySheet(BuildContext context, WidgetRef ref) async {
    final palette = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final selected = ref.watch(currencyProvider);
            final palette = context.palette;
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.88,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Choose currency',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Changes display format only. Values are not converted between currencies.',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final currency in AppCurrency.supported)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: palette.surfaceAlt,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            currency.symbol,
                            style: TextStyle(
                              fontSize: currency.symbol.length > 1 ? 14 : 18,
                              fontWeight: FontWeight.w700,
                              color: palette.ink,
                            ),
                          ),
                        ),
                        title: Text(
                          currency.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: palette.ink,
                          ),
                        ),
                        subtitle: Text(
                          currency.code,
                          style: TextStyle(color: palette.secondaryText),
                        ),
                        trailing: selected == currency
                            ? const Icon(Icons.check_circle_rounded, color: AppColors.blushPink)
                            : Icon(Icons.circle_outlined, color: palette.border),
                        onTap: () {
                          ref.read(currencyProvider.notifier).setCurrency(currency);
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final currency = ref.watch(currencyProvider);
    final themeMode = ref.watch(themeModeProvider);
    final notifications = ref.watch(notificationPreferencesProvider);
    final isDark = themeMode == ThemeMode.dark;
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 12),
                child: child,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Take control of your money.',
                  style: TextStyle(
                    fontSize: 13,
                    color: palette.secondaryText,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.balanceGradient,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: palette.shadow,
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: AppColors.lightCream.withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.darkCharcoal.withValues(alpha: 0.12)),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 34,
                          color: AppColors.darkCharcoal,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkCharcoal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              profile.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.darkCharcoal.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => _openEditProfile(context),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.lightCream.withValues(alpha: 0.8),
                          foregroundColor: AppColors.darkCharcoal,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Edit',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SettingsSection(
                  title: 'Currency',
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: const SettingsIconBadge(icon: Icons.payments_outlined),
                      title: Text(
                        'Display currency',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: palette.ink,
                        ),
                      ),
                      subtitle: Text(
                        'Applied across the whole app',
                        style: TextStyle(fontSize: 12, color: palette.secondaryText),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: palette.surfaceAlt,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                '${currency.code} ${currency.symbol}',
                                key: ValueKey(currency.code),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: palette.ink,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.chevron_right_rounded, color: palette.secondaryText),
                        ],
                      ),
                      onTap: () => _openCurrencySheet(context, ref),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline_rounded, size: 16, color: palette.secondaryText),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Changing currency changes the display format only — amounts are not converted between currencies.',
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.4,
                                color: palette.secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SettingsSection(
                  title: 'Appearance',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: _AppearanceOption(
                              label: 'Light',
                              icon: Icons.light_mode_rounded,
                              selected: !isDark,
                              onTap: () => ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(ThemeMode.light),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _AppearanceOption(
                              label: 'Dark',
                              icon: Icons.dark_mode_rounded,
                              selected: isDark,
                              onTap: () => ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(ThemeMode.dark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SettingsSection(
                  title: 'Notifications',
                  subtitle: 'Preference toggles only — this in-memory version does not send notifications.',
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      secondary: const SettingsIconBadge(icon: Icons.account_balance_wallet_outlined),
                      title: Text(
                        'Budget limit alerts',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.ink),
                      ),
                      subtitle: Text(
                        'When spending approaches a monthly limit',
                        style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                      ),
                      value: notifications.budgetLimitAlerts,
                      onChanged: (value) => ref
                          .read(notificationPreferencesProvider.notifier)
                          .setBudgetLimitAlerts(value),
                    ),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      secondary: const SettingsIconBadge(icon: Icons.savings_outlined),
                      title: Text(
                        'Savings goal reminders',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.ink),
                      ),
                      subtitle: Text(
                        'Gentle nudges toward your goals',
                        style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                      ),
                      value: notifications.savingsGoalReminders,
                      onChanged: (value) => ref
                          .read(notificationPreferencesProvider.notifier)
                          .setSavingsGoalReminders(value),
                    ),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      secondary: const SettingsIconBadge(icon: Icons.insights_outlined),
                      title: Text(
                        'Weekly spending summaries',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.ink),
                      ),
                      subtitle: Text(
                        'A weekly recap of where money went',
                        style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                      ),
                      value: notifications.weeklySpendingSummaries,
                      onChanged: (value) => ref
                          .read(notificationPreferencesProvider.notifier)
                          .setWeeklySpendingSummaries(value),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SettingsSection(
                  title: 'Privacy & App Info',
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: const SettingsIconBadge(icon: Icons.privacy_tip_outlined),
                      title: Text(
                        'Privacy',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.ink),
                      ),
                      subtitle: Text(
                        'How in-memory data is handled',
                        style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: palette.secondaryText),
                      onTap: () => _openPrivacy(context),
                    ),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      leading: const SettingsIconBadge(icon: Icons.info_outline_rounded),
                      title: Text(
                        'App Information',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.ink),
                      ),
                      subtitle: Text(
                        'Expense Tracker · Version 1.0.0+1',
                        style: TextStyle(fontSize: 11.5, color: palette.secondaryText),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: palette.secondaryText),
                      onTap: () => _openAppInfo(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? palette.surfaceAlt : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.blushPink : palette.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: palette.ink),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: palette.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
