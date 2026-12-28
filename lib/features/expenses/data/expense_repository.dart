import 'package:expense_tracker/features/expenses/models/expense.dart';

class ExpenseRepository {
  final List<Expense> _expenses = <Expense>[
    Expense(
      id: '1',
      title: 'Spotify Premium',
      amount: 9.99,
      category: 'Entertainment',
      date: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Expense(
      id: '2',
      title: 'ChatGPT Plus',
      amount: 20.00,
      category: 'Bills',
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Expense(
      id: '3',
      title: 'Netflix',
      amount: 15.49,
      category: 'Entertainment',
      date: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  Future<List<Expense>> fetchExpenses() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return List<Expense>.from(_expenses);
  }

  Future<Expense> addExpense({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
  }) async {
    final expense = Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      category: category,
      date: date,
    );
    _expenses.add(expense);
    return expense;
  }

  Future<void> updateExpense(Expense updatedExpense) async {
    final index = _expenses.indexWhere(
      (expense) => expense.id == updatedExpense.id,
    );
    if (index != -1) {
      _expenses[index] = updatedExpense;
    }
  }

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((expense) => expense.id == id);
  }
}
