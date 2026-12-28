import 'package:expense_tracker/features/budgets/models/budget.dart';

class BudgetRepository {
  final List<Budget> _budgets = <Budget>[];

  Future<List<Budget>> fetchBudgets() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<Budget>.unmodifiable(_budgets);
  }

  Future<void> addBudget(Budget budget) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _budgets.add(budget);
  }

  Future<void> updateBudget(Budget budget) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final index = _budgets.indexWhere((item) => item.id == budget.id);
    if (index == -1) {
      throw Exception('Budget not found');
    }
    _budgets[index] = budget;
  }

  Future<void> deleteBudget(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _budgets.removeWhere((item) => item.id == id);
  }
}
