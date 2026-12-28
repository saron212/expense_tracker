import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/expenses/models/expense.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';
import 'package:expense_tracker/features/income/models/income.dart';
import 'package:expense_tracker/features/income/presentation/providers/income_providers.dart';

enum ReportPeriod { week, month, year }

class ReportMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void setMonth(DateTime month) {
    state = DateTime(month.year, month.month);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1);
  }
}

final reportMonthProvider = NotifierProvider<ReportMonthNotifier, DateTime>(
  ReportMonthNotifier.new,
);

class ReportPeriodNotifier extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() {
    return ReportPeriod.month;
  }

  void setPeriod(ReportPeriod period) {
    state = period;
  }
}

final reportPeriodProvider =
    NotifierProvider<ReportPeriodNotifier, ReportPeriod>(
  ReportPeriodNotifier.new,
);

class ReportTabNotifier extends Notifier<String> {
  @override
  String build() {
    return 'Expenses';
  }

  void setTab(String tab) {
    state = tab;
  }
}

final reportTabProvider = NotifierProvider<ReportTabNotifier, String>(
  ReportTabNotifier.new,
);

bool _inSelectedPeriod(DateTime date, ReportPeriod period, DateTime selectedMonth) {
  final now = DateTime.now();
  if (period == ReportPeriod.month) {
    return date.year == selectedMonth.year && date.month == selectedMonth.month;
  }
  if (period == ReportPeriod.year) {
    return date.year == selectedMonth.year;
  }
  final startOfWeek = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: now.weekday - DateTime.monday));
  final endOfWeek = startOfWeek.add(const Duration(days: 7));
  final dateOnly = DateTime(date.year, date.month, date.day);
  return !dateOnly.isBefore(startOfWeek) && dateOnly.isBefore(endOfWeek);
}

final filteredReportExpensesProvider = Provider<List<Expense>>((ref) {
  final expenses = ref.watch(expenseListProvider).value ?? const <Expense>[];
  final period = ref.watch(reportPeriodProvider);
  final month = ref.watch(reportMonthProvider);
  final result = expenses
      .where((expense) => _inSelectedPeriod(expense.date, period, month))
      .toList();
  result.sort((a, b) => b.date.compareTo(a.date));
  return result;
});

final filteredReportIncomesProvider = Provider<List<Income>>((ref) {
  final incomes = ref.watch(incomeListProvider).value ?? const <Income>[];
  final period = ref.watch(reportPeriodProvider);
  final month = ref.watch(reportMonthProvider);
  final result = incomes
      .where((income) => _inSelectedPeriod(income.date, period, month))
      .toList();
  result.sort((a, b) => b.date.compareTo(a.date));
  return result;
});

final reportExpenseTotalProvider = Provider<double>((ref) {
  final expenses = ref.watch(filteredReportExpensesProvider);
  double total = 0;
  for (final expense in expenses) {
    total += expense.amount;
  }
  return total;
});

final reportIncomeTotalProvider = Provider<double>((ref) {
  final incomes = ref.watch(filteredReportIncomesProvider);
  double total = 0;
  for (final income in incomes) {
    total += income.amount;
  }
  return total;
});

final reportExpenseCategoryTotalsProvider = Provider<Map<String, double>>((ref) {
  final expenses = ref.watch(filteredReportExpensesProvider);
  final totals = <String, double>{};
  for (final expense in expenses) {
    totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
  }
  final sortedKeys = totals.keys.toList()
    ..sort((a, b) => (totals[b] ?? 0).compareTo(totals[a] ?? 0));
  return <String, double>{
    for (final key in sortedKeys) key: totals[key] ?? 0,
  };
});

final reportIncomeCategoryTotalsProvider = Provider<Map<String, double>>((ref) {
  final incomes = ref.watch(filteredReportIncomesProvider);
  final totals = <String, double>{};
  for (final income in incomes) {
    totals[income.category] = (totals[income.category] ?? 0) + income.amount;
  }
  final sortedKeys = totals.keys.toList()
    ..sort((a, b) => (totals[b] ?? 0).compareTo(totals[a] ?? 0));
  return <String, double>{
    for (final key in sortedKeys) key: totals[key] ?? 0,
  };
});

final reportAverageExpenseProvider = Provider<double>((ref) {
  final expenses = ref.watch(filteredReportExpensesProvider);
  if (expenses.isEmpty) {
    return 0;
  }
  return ref.watch(reportExpenseTotalProvider) / expenses.length;
});

final reportHighestExpenseCategoryProvider = Provider<String>((ref) {
  final totals = ref.watch(reportExpenseCategoryTotalsProvider);
  if (totals.isEmpty) {
    return 'None';
  }
  return totals.keys.first;
});
