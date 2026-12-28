import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/expenses/data/expense_repository.dart';
import 'package:expense_tracker/features/expenses/models/expense.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository();
});

class ExpenseListNotifier extends AsyncNotifier<List<Expense>> {
  @override
  Future<List<Expense>> build() async {
    return ref.read(expenseRepositoryProvider).fetchExpenses();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(expenseRepositoryProvider).fetchExpenses(),
    );
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
  }) async {
    state = await AsyncValue.guard(() async {
      final expense = await ref.read(expenseRepositoryProvider).addExpense(
        title: title,
        amount: amount,
        category: category,
        date: date,
      );
      return <Expense>[...(state.value ?? const <Expense>[]), expense];
    });
  }

  Future<void> updateExpense(Expense updatedExpense) async {
    state = await AsyncValue.guard(() async {
      await ref.read(expenseRepositoryProvider).updateExpense(updatedExpense);
      final current = state.value ?? const <Expense>[];
      return current
          .map((expense) =>
              expense.id == updatedExpense.id ? updatedExpense : expense)
          .toList();
    });
  }

  Future<void> deleteExpense(String id) async {
    state = await AsyncValue.guard(() async {
      await ref.read(expenseRepositoryProvider).deleteExpense(id);
      final current = state.value ?? const <Expense>[];
      return current.where((expense) => expense.id != id).toList();
    });
  }
}

final expenseListProvider =
    AsyncNotifierProvider<ExpenseListNotifier, List<Expense>>(
      ExpenseListNotifier.new,
      retry: (retryCount, error) => null,
    );

class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() {
    return 'All';
  }

  void selectCategory(String category) {
    state = category;
  }
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String>(
      SelectedCategoryNotifier.new,
    );

final filteredExpensesProvider = Provider<AsyncValue<List<Expense>>>((ref) {
  final expensesAsync = ref.watch(expenseListProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);

  return expensesAsync.whenData((expenses) {
    if (selectedCategory == 'All') {
      return expenses;
    }
    return expenses
        .where((expense) => expense.category == selectedCategory)
        .toList();
  });
});

final totalAmountProvider = Provider<double>((ref) {
  final expenses = ref.watch(expenseListProvider).value ?? const <Expense>[];
  double total = 0;
  for (final expense in expenses) {
    total += expense.amount;
  }
  return total;
});

final categoryTotalsProvider = Provider<Map<String, double>>((ref) {
  final expenses = ref.watch(expenseListProvider).value ?? const <Expense>[];
  final totals = <String, double>{};
  for (final expense in expenses) {
    totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
  }
  return totals;
});
