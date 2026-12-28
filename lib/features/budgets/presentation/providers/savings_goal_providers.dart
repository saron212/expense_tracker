import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/budgets/data/savings_goal_repository.dart';
import 'package:expense_tracker/features/budgets/models/savings_goal.dart';

final savingsGoalRepositoryProvider = Provider<SavingsGoalRepository>((ref) {
  return SavingsGoalRepository();
});

class SavingsGoalListNotifier extends AsyncNotifier<List<SavingsGoal>> {
  late final SavingsGoalRepository _repository;

  @override
  Future<List<SavingsGoal>> build() async {
    _repository = ref.watch(savingsGoalRepositoryProvider);
    return _repository.fetchGoals();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<SavingsGoal>>();
    state = await AsyncValue.guard(() => _repository.fetchGoals());
  }

  Future<void> addGoal(SavingsGoal goal) async {
    state = const AsyncLoading<List<SavingsGoal>>();
    state = await AsyncValue.guard(() async {
      await _repository.addGoal(goal);
      return _repository.fetchGoals();
    });
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    state = const AsyncLoading<List<SavingsGoal>>();
    state = await AsyncValue.guard(() async {
      await _repository.updateGoal(goal);
      return _repository.fetchGoals();
    });
  }

  Future<void> deleteGoal(String id) async {
    state = const AsyncLoading<List<SavingsGoal>>();
    state = await AsyncValue.guard(() async {
      await _repository.deleteGoal(id);
      return _repository.fetchGoals();
    });
  }

  Future<void> addMoneyToGoal(String id, double amount) async {
    final current = state.value ?? const <SavingsGoal>[];
    final goal = current.where((item) => item.id == id).firstOrNull;
    if (goal == null) {
      return;
    }
    await updateGoal(goal.copyWith(savedAmount: goal.savedAmount + amount));
  }
}

final savingsGoalListProvider =
    AsyncNotifierProvider<SavingsGoalListNotifier, List<SavingsGoal>>(
  SavingsGoalListNotifier.new,
);

final totalSavingsTargetProvider = Provider<double>((ref) {
  final goals = ref.watch(savingsGoalListProvider).value ?? const <SavingsGoal>[];
  double total = 0;
  for (final goal in goals) {
    total += goal.targetAmount;
  }
  return total;
});

final totalSavingsSavedProvider = Provider<double>((ref) {
  final goals = ref.watch(savingsGoalListProvider).value ?? const <SavingsGoal>[];
  double total = 0;
  for (final goal in goals) {
    total += goal.savedAmount;
  }
  return total;
});
