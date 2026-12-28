import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expense_tracker/features/budgets/models/budget.dart';
import 'package:expense_tracker/features/budgets/models/savings_goal.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/budget_providers.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/savings_goal_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';
import 'package:expense_tracker/features/income/presentation/providers/income_providers.dart';
import 'package:expense_tracker/main.dart';

void main() {
  test('Budget notifier prevents duplicate category+month and supports edit/delete', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(budgetListProvider.notifier);
    await container.read(budgetListProvider.future);

    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);

    final first = Budget(id: '1', category: 'Food', monthlyLimit: 300, month: month, createdDate: now);
    expect(await notifier.addBudget(first), isNull);
    expect(await notifier.addBudget(first), isNotNull);
    expect((container.read(budgetListProvider).value ?? const []).length, 1);

    final otherMonth = Budget(id: '2', category: 'Food', monthlyLimit: 200, month: nextMonth, createdDate: now);
    expect(await notifier.addBudget(otherMonth), isNull);
    expect((container.read(budgetListProvider).value ?? const []).length, 2);

    final updated = first.copyWith(monthlyLimit: 400);
    expect(await notifier.updateBudget(updated), isNull);
    expect((container.read(budgetListProvider).value ?? const []).first.monthlyLimit, 400);

    await notifier.deleteBudget('1');
    expect((container.read(budgetListProvider).value ?? const []).length, 1);
  });

  test('Budget derived spending uses selected month real expenses and updates status', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final expenses = container.read(expenseListProvider.notifier);
    await container.read(expenseListProvider.future);
    final now = DateTime.now();
    await expenses.addExpense(
      title: 'Groceries',
      amount: 160,
      category: 'Food',
      date: now,
    );

    final budget = Budget(
      id: 'b1',
      category: 'Food',
      monthlyLimit: 200,
      month: now,
      createdDate: now,
    );
    await container.read(budgetListProvider.notifier).addBudget(budget);
    await container.read(budgetListProvider.future);

    container.read(planMonthProvider.notifier).setMonth(now);
    expect(container.read(expenseTotalsForPlanMonthProvider)['Food'], 160);
    expect(container.read(totalSpentForBudgetedCategoriesProvider), 160);
    expect(container.read(totalBudgetedForMonthProvider), 200);

    // Previous month has no matching budget and no matching spending
    container.read(planMonthProvider.notifier).setMonth(DateTime(now.year, now.month - 1));
    expect(container.read(budgetsForSelectedMonthProvider), isEmpty);
    expect(container.read(totalSpentForBudgetedCategoriesProvider), 0);
  });

  test('Savings goals track contributions separately and complete cleanly', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(savingsGoalListProvider.future);
    await container.read(expenseListProvider.future);
    await container.read(incomeListProvider.future);
    final expenseBefore = container.read(totalAmountProvider);
    final incomeBefore = container.read(totalIncomeProvider);

    final goal = SavingsGoal(
      id: 'g1',
      name: 'Emergency Fund',
      targetAmount: 1000,
      savedAmount: 200,
      createdDate: DateTime.now(),
    );
    final notifier = container.read(savingsGoalListProvider.notifier);
    await notifier.addGoal(goal);
    await notifier.addMoneyToGoal('g1', 300);

    final updated = (container.read(savingsGoalListProvider).value ?? const []).single;
    expect(updated.savedAmount, 500);
    expect(updated.remainingAmount, 500);
    expect(updated.progress, 0.5);
    expect(updated.isCompleted, isFalse);

    await notifier.addMoneyToGoal('g1', 500);
    final done = (container.read(savingsGoalListProvider).value ?? const []).single;
    expect(done.savedAmount, 1000);
    expect(done.remainingAmount, 0);
    expect(done.progress, 1.0);
    expect(done.isCompleted, isTrue);

    expect(container.read(totalAmountProvider), expenseBefore);
    expect(container.read(totalIncomeProvider), incomeBefore);

    await notifier.deleteGoal('g1');
    expect((container.read(savingsGoalListProvider).value ?? const []), isEmpty);
  });

  testWidgets('Plan screen renders budgets, goals and 320px layout without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 900));
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const ProviderScope(child: ExpenseTrackerApp()));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Plan'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('My Plan'), findsWidgets);
    expect(find.text('Budgets'), findsWidgets);
    expect(tester.takeException(), isNull);

    final context = tester.element(find.text('My Plan').first);
    final container = ProviderScope.containerOf(context);
    final month = DateTime.now();
    await tester.runAsync(() async {
      await container.read(budgetListProvider.notifier).addBudget(
            Budget(id: 'b-ui', category: 'Food', monthlyLimit: 500, month: month, createdDate: month),
          );
      await container.read(savingsGoalListProvider.notifier).addGoal(
            SavingsGoal(id: 'g-ui', name: 'Buy a Laptop', targetAmount: 1200, savedAmount: 300, createdDate: month),
          );
    });

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Food'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Goals').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Buy a Laptop'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
