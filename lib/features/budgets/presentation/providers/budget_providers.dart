import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/budgets/data/budget_repository.dart';
import 'package:expense_tracker/features/budgets/models/budget.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository();
});

class BudgetListNotifier extends AsyncNotifier<List<Budget>> {
  late final BudgetRepository _repository;

  @override
  Future<List<Budget>> build() async {
    _repository = ref.watch(budgetRepositoryProvider);
    return _repository.fetchBudgets();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Budget>>();
    state = await AsyncValue.guard(() => _repository.fetchBudgets());
  }

  Future<String?> addBudget(Budget budget) async {
    final current = state.value ?? const <Budget>[];
    final exists = current.any((item) =>
        item.category == budget.category &&
        item.normalizedMonth.year == budget.normalizedMonth.year &&
        item.normalizedMonth.month == budget.normalizedMonth.month);
    if (exists) {
      return 'A budget for this category and month already exists.';
    }
    state = const AsyncLoading<List<Budget>>();
    state = await AsyncValue.guard(() async {
      await _repository.addBudget(budget);
      return _repository.fetchBudgets();
    });
    return null;
  }

  Future<String?> updateBudget(Budget budget) async {
    final current = state.value ?? const <Budget>[];
    final exists = current.any((item) =>
        item.id != budget.id &&
        item.category == budget.category &&
        item.normalizedMonth.year == budget.normalizedMonth.year &&
        item.normalizedMonth.month == budget.normalizedMonth.month);
    if (exists) {
      return 'A budget for this category and month already exists.';
    }
    state = const AsyncLoading<List<Budget>>();
    state = await AsyncValue.guard(() async {
      await _repository.updateBudget(budget);
      return _repository.fetchBudgets();
    });
    return null;
  }

  Future<void> deleteBudget(String id) async {
    state = const AsyncLoading<List<Budget>>();
    state = await AsyncValue.guard(() async {
      await _repository.deleteBudget(id);
      return _repository.fetchBudgets();
    });
  }
}

final budgetListProvider =
    AsyncNotifierProvider<BudgetListNotifier, List<Budget>>(
  BudgetListNotifier.new,
);

class PlanMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void setMonth(DateTime month) {
    state = DateTime(month.year, month.month);
  }
}

final planMonthProvider = NotifierProvider<PlanMonthNotifier, DateTime>(
  PlanMonthNotifier.new,
);

class PlanTabNotifier extends Notifier<String> {
  @override
  String build() => 'Budgets';

  void setTab(String tab) {
    state = tab;
  }
}

final planTabProvider = NotifierProvider<PlanTabNotifier, String>(
  PlanTabNotifier.new,
);

final budgetsForSelectedMonthProvider = Provider<List<Budget>>((ref) {
  final budgets = ref.watch(budgetListProvider).value ?? const <Budget>[];
  final month = ref.watch(planMonthProvider);
  final filtered = budgets
      .where((budget) =>
          budget.normalizedMonth.year == month.year &&
          budget.normalizedMonth.month == month.month)
      .toList();
  filtered.sort((a, b) => a.category.compareTo(b.category));
  return filtered;
});

final expenseTotalsForPlanMonthProvider = Provider<Map<String, double>>((ref) {
  final expenses = ref.watch(expenseListProvider).value ?? const [];
  final month = ref.watch(planMonthProvider);
  final totals = <String, double>{};
  for (final expense in expenses) {
    if (expense.date.year == month.year && expense.date.month == month.month) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }
  }
  return totals;
});

final totalBudgetedForMonthProvider = Provider<double>((ref) {
  final budgets = ref.watch(budgetsForSelectedMonthProvider);
  double total = 0;
  for (final budget in budgets) {
    total += budget.monthlyLimit;
  }
  return total;
});

final totalSpentForBudgetedCategoriesProvider = Provider<double>((ref) {
  final budgets = ref.watch(budgetsForSelectedMonthProvider);
  final totals = ref.watch(expenseTotalsForPlanMonthProvider);
  double total = 0;
  for (final budget in budgets) {
    total += totals[budget.category] ?? 0;
  }
  return total;
});
