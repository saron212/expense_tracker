import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/settings/models/app_currency.dart';
import 'package:expense_tracker/features/settings/models/notification_preferences.dart';
import 'package:expense_tracker/features/settings/models/user_profile.dart';

class UserProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    return const UserProfile(
      displayName: 'Expense Tracker User',
      email: 'No email added yet',
    );
  }

  void updateProfile({required String displayName, required String email}) {
    state = state.copyWith(
      displayName: displayName.trim(),
      email: email.trim().isEmpty ? 'No email added yet' : email.trim(),
    );
  }
}

final userProfileProvider =
    NotifierProvider<UserProfileNotifier, UserProfile>(
  UserProfileNotifier.new,
);

class CurrencyNotifier extends Notifier<AppCurrency> {
  @override
  AppCurrency build() => AppCurrency.usd;

  void setCurrency(AppCurrency currency) {
    state = currency;
  }
}

final currencyProvider = NotifierProvider<CurrencyNotifier, AppCurrency>(
  CurrencyNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class NotificationPreferencesNotifier
    extends Notifier<NotificationPreferences> {
  @override
  NotificationPreferences build() => const NotificationPreferences();

  void setBudgetLimitAlerts(bool value) {
    state = state.copyWith(budgetLimitAlerts: value);
  }

  void setSavingsGoalReminders(bool value) {
    state = state.copyWith(savingsGoalReminders: value);
  }

  void setWeeklySpendingSummaries(bool value) {
    state = state.copyWith(weeklySpendingSummaries: value);
  }
}

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesNotifier, NotificationPreferences>(
  NotificationPreferencesNotifier.new,
);

final moneyFormatterProvider = Provider<MoneyFormatter>((ref) {
  final currency = ref.watch(currencyProvider);
  return MoneyFormatter(currency);
});
