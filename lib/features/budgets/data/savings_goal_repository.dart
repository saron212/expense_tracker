import 'package:expense_tracker/features/budgets/models/savings_goal.dart';

class SavingsGoalRepository {
  final List<SavingsGoal> _goals = <SavingsGoal>[];

  Future<List<SavingsGoal>> fetchGoals() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<SavingsGoal>.unmodifiable(_goals);
  }

  Future<void> addGoal(SavingsGoal goal) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _goals.add(goal);
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final index = _goals.indexWhere((item) => item.id == goal.id);
    if (index == -1) {
      throw Exception('Savings goal not found');
    }
    _goals[index] = goal;
  }

  Future<void> deleteGoal(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _goals.removeWhere((item) => item.id == id);
  }
}
