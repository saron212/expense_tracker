class NotificationPreferences {
  final bool budgetLimitAlerts;
  final bool savingsGoalReminders;
  final bool weeklySpendingSummaries;

  const NotificationPreferences({
    this.budgetLimitAlerts = true,
    this.savingsGoalReminders = true,
    this.weeklySpendingSummaries = false,
  });

  NotificationPreferences copyWith({
    bool? budgetLimitAlerts,
    bool? savingsGoalReminders,
    bool? weeklySpendingSummaries,
  }) {
    return NotificationPreferences(
      budgetLimitAlerts: budgetLimitAlerts ?? this.budgetLimitAlerts,
      savingsGoalReminders: savingsGoalReminders ?? this.savingsGoalReminders,
      weeklySpendingSummaries:
          weeklySpendingSummaries ?? this.weeklySpendingSummaries,
    );
  }
}
