import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';
import 'package:expense_tracker/features/income/data/income_repository.dart';
import 'package:expense_tracker/features/income/models/income.dart';

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return IncomeRepository();
});

class IncomeListNotifier extends AsyncNotifier<List<Income>> {
  @override
  Future<List<Income>> build() async {
    return ref.read(incomeRepositoryProvider).fetchIncomes();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(incomeRepositoryProvider).fetchIncomes(),
    );
  }

  Future<void> addIncome({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
  }) async {
    state = await AsyncValue.guard(() async {
      final income = await ref.read(incomeRepositoryProvider).addIncome(
        title: title,
        amount: amount,
        category: category,
        date: date,
      );
      return <Income>[...(state.value ?? const <Income>[]), income];
    });
  }

  Future<void> updateIncome(Income updatedIncome) async {
    state = await AsyncValue.guard(() async {
      await ref.read(incomeRepositoryProvider).updateIncome(updatedIncome);
      final current = state.value ?? const <Income>[];
      return current
          .map((income) => income.id == updatedIncome.id ? updatedIncome : income)
          .toList();
    });
  }

  Future<void> deleteIncome(String id) async {
    state = await AsyncValue.guard(() async {
      await ref.read(incomeRepositoryProvider).deleteIncome(id);
      final current = state.value ?? const <Income>[];
      return current.where((income) => income.id != id).toList();
    });
  }
}

final incomeListProvider =
    AsyncNotifierProvider<IncomeListNotifier, List<Income>>(
      IncomeListNotifier.new,
      retry: (retryCount, error) => null,
    );

final totalIncomeProvider = Provider<double>((ref) {
  final incomes = ref.watch(incomeListProvider).value ?? const <Income>[];
  double total = 0;
  for (final income in incomes) {
    total += income.amount;
  }
  return total;
});

final netBalanceProvider = Provider<double>((ref) {
  final totalIncome = ref.watch(totalIncomeProvider);
  final totalExpenses = ref.watch(totalAmountProvider);
  return totalIncome - totalExpenses;
});
