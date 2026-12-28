import 'package:expense_tracker/features/income/models/income.dart';

class IncomeRepository {
  final List<Income> _incomes = <Income>[];

  Future<List<Income>> fetchIncomes() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List<Income>.from(_incomes);
  }

  Future<Income> addIncome({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
  }) async {
    final income = Income(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      category: category,
      date: date,
    );
    _incomes.add(income);
    return income;
  }

  Future<void> updateIncome(Income updatedIncome) async {
    final index = _incomes.indexWhere((income) => income.id == updatedIncome.id);
    if (index != -1) {
      _incomes[index] = updatedIncome;
    }
  }

  Future<void> deleteIncome(String id) async {
    _incomes.removeWhere((income) => income.id == id);
  }
}
