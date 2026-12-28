import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expense_tracker/features/budgets/models/budget.dart';
import 'package:expense_tracker/features/budgets/models/savings_goal.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/budget_providers.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/savings_goal_providers.dart';
import 'package:expense_tracker/features/budgets/presentation/screens/budget_form_screen.dart';
import 'package:expense_tracker/features/budgets/presentation/screens/savings_goal_form_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/report_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/transactions_screen.dart';
import 'package:expense_tracker/features/income/presentation/providers/income_providers.dart';
import 'package:expense_tracker/features/income/presentation/screens/income_form_screen.dart';
import 'package:expense_tracker/features/income/presentation/screens/income_screen.dart';
import 'package:expense_tracker/features/settings/models/app_currency.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';
import 'package:expense_tracker/main.dart';

Future<void> pumpFrames(WidgetTester tester, [int ms = 900]) async {
  for (var elapsed = 0; elapsed < ms; elapsed += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void clearSnackBars(WidgetTester tester) {
  final scaffolds = find.byType(Scaffold);
  if (scaffolds.evaluate().isNotEmpty) {
    ScaffoldMessenger.of(tester.element(scaffolds.first)).clearSnackBars();
  }
}

void expectNoFlutterExceptions(WidgetTester tester, [String contextLabel = '']) {
  final errors = <Object>[];
  Object? e;
  while ((e = tester.takeException()) != null) {
    errors.add(e!);
  }
  expect(errors, isEmpty, reason: 'Exceptions at $contextLabel: $errors');
}

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(800, 1000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const ProviderScope(child: ExpenseTrackerApp()));
  await pumpFrames(tester, 1300);
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ExpenseTrackerApp)));

Future<void> tapNav(WidgetTester tester, String label) async {
  clearSnackBars(tester);
  await tester.pump();
  final target = find.descendant(
    of: find.byType(BottomAppBar),
    matching: find.text(label),
  );
  await tester.tap(target);
  await pumpFrames(tester, 400);
}

Future<void> runTimed(
  WidgetTester tester,
  Future<void> Function() action, [
  int ms = 300,
]) async {
  final future = action();
  await pumpFrames(tester, ms);
  await future;
}

Future<void> tapFinder(WidgetTester tester, Finder finder, [int ms = 500]) async {
  clearSnackBars(tester);
  await tester.pump(const Duration(milliseconds: 50));
  final target = finder.evaluate().length > 1 ? finder.first : finder;
  await tester.ensureVisible(target);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(target);
  await pumpFrames(tester, ms);
}

Future<void> pickDropdown(WidgetTester tester, String label) async {
  final dropdown = find.byType(DropdownButtonFormField<String>).first;
  await tester.ensureVisible(dropdown);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(dropdown);
  await pumpFrames(tester, 400);
  final options = find.widgetWithText(DropdownMenuItem<String>, label);
  await tester.ensureVisible(options.last);
  await tester.pump(const Duration(milliseconds: 150));
  await tester.tap(options.last, warnIfMissed: false);
  await pumpFrames(tester, 300);
}

Finder listTileOfText(String text) {
  return find.ancestor(of: find.text(text), matching: find.byType(ListTile));
}

Future<void> fillExpenseForm(
  WidgetTester tester, {
  required String title,
  required String amount,
  required String category,
}) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Title'), title);
  await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), amount);
  await pickDropdown(tester, category);
}

void main() {
  testWidgets('branding, bottom navigation, center plus and tab state preservation', (tester) async {
    await pumpApp(tester);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, 'Expense Tracker');
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Take control of your money.'), findsOneWidget);
    expect(find.textContaining('FISCUS'), findsNothing);

    await tapNav(tester, 'Report');
    await pumpFrames(tester, 400);
    expect(find.text('Spending Overview'), findsOneWidget);

    await tapFinder(tester, find.text('Income'), 400);
    final container = containerOf(tester);
    expect(container.read(reportTabProvider), 'Income');

    await tapNav(tester, 'Plan');
    expect(find.text('My Plan'), findsOneWidget);
    await tapFinder(tester, find.text('Goals'), 500);
    expect(container.read(planTabProvider), 'Goals');

    await tapNav(tester, 'Settings');
    expect(find.text('Display currency'), findsOneWidget);
    expect(find.text('Take control of your money.'), findsOneWidget);
    expect(find.textContaining('FISCUS'), findsNothing);

    await tapNav(tester, 'Report');
    expect(container.read(reportTabProvider), 'Income');
    await tapNav(tester, 'Plan');
    expect(container.read(planTabProvider), 'Goals');
    expect(find.text('Savings Goals'), findsOneWidget);

    await tapNav(tester, 'Home');
    final homeScrollable = find.byType(Scrollable).first;
    await tester.drag(homeScrollable, const Offset(0, -350));
    await pumpFrames(tester, 300);
    final scrollPos = tester.state<ScrollableState>(homeScrollable).position.pixels;
    expect(scrollPos, greaterThan(0));
    await tapNav(tester, 'Settings');
    await tapNav(tester, 'Home');
    expect(tester.state<ScrollableState>(homeScrollable).position.pixels, scrollPos);

    final fab = find.byType(FloatingActionButton);
    expect(fab, findsOneWidget);
    await tester.tap(fab);
    await pumpFrames(tester, 500);
    expect(find.widgetWithText(AppBar, 'Add Expense'), findsOneWidget);
    await tapFinder(tester, find.text('Cancel'), 400);
    expect(find.text('Net Balance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('complete expense flow: budget UI, add via quick action/FAB, report, edit no duplicates, delete', (tester) async {
    await pumpApp(tester);
    final container = containerOf(tester);

    expect(container.read(expenseListProvider).value!.length, 3);
    expect(container.read(totalAmountProvider), closeTo(45.48, 0.001));
    expect(container.read(totalIncomeProvider), 0);

    await tapNav(tester, 'Plan');
    await tapFinder(tester, find.text('Add budget'), 500);
    expect(find.widgetWithText(AppBar, 'Add Budget'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Monthly limit'), '100');
    await tapFinder(tester, find.text('Create Budget'), 1500);
    expect(container.read(budgetListProvider).value!.length, 1);
    expect(find.text('Food'), findsWidgets);
    expect(find.text('On track'), findsOneWidget);

    await tapNav(tester, 'Home');
    await tapFinder(tester, find.text('Add Expense'), 500);
    expect(find.widgetWithText(AppBar, 'Add Expense'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await pumpFrames(tester, 300);
    expect(find.text('Enter an expense title'), findsOneWidget);
    expect(find.text('Enter an amount'), findsOneWidget);

    await fillExpenseForm(tester, title: 'Weekly Groceries', amount: '40.50', category: 'Food');
    await tapFinder(tester, find.widgetWithText(FilledButton, 'Save'), 700);

    expect(container.read(expenseListProvider).value!.length, 4);
    expect(find.text('Weekly Groceries'), findsOneWidget);
    expect(container.read(totalAmountProvider), closeTo(85.98, 0.001));
    expect(find.textContaining('85.98'), findsWidgets);

    await tester.tap(find.byType(FloatingActionButton));
    await pumpFrames(tester, 500);
    await fillExpenseForm(tester, title: 'Restaurant Dinner', amount: '45.00', category: 'Food');
    await tapFinder(tester, find.widgetWithText(FilledButton, 'Save'), 700);

    await tester.tap(find.byType(FloatingActionButton));
    await pumpFrames(tester, 500);
    await fillExpenseForm(tester, title: 'Coffee Beans', amount: '20.00', category: 'Food');
    await tapFinder(tester, find.widgetWithText(FilledButton, 'Save'), 700);

    expect(container.read(expenseListProvider).value!.length, 6);
    expect(container.read(totalAmountProvider), closeTo(150.98, 0.001));

    await tapNav(tester, 'Plan');
    expect(find.text('Near limit'), findsNothing);
    expect(find.text('Over budget'), findsOneWidget);
    expect(find.text('Over by'), findsWidgets);
    expect(container.read(totalSpentForBudgetedCategoriesProvider), closeTo(105.50, 0.001));

    await tapFinder(tester, find.text('Add budget'), 500);
    await tester.enterText(find.widgetWithText(TextFormField, 'Monthly limit'), '80');
    await tapFinder(tester, find.text('Create Budget'), 600);
    expect(find.text('A budget for this category and month already exists.'), findsOneWidget);
    expect(container.read(budgetListProvider).value!.length, 1);
    expect(find.widgetWithText(AppBar, 'Add Budget'), findsOneWidget);
    clearSnackBars(tester);
    await tester.pump();
    await tapFinder(tester, find.text('Cancel'), 400);

    await tapNav(tester, 'Home');
    await tapFinder(tester, find.text('See All'), 600);
    expect(find.byType(TransactionsScreen), findsOneWidget);
    expect(find.text('All Transactions'), findsOneWidget);

    await pickDropdown(tester, 'Food');
    expect(container.read(selectedCategoryProvider), 'Food');
    expect(container.read(filteredExpensesProvider).value!.length, 3);
    await pickDropdown(tester, 'All');
    expect(container.read(filteredExpensesProvider).value!.length, 6);

    final groceriesTile = listTileOfText('Weekly Groceries');
    await tester.ensureVisible(groceriesTile);
    await pumpFrames(tester, 300);
    await tester.tap(find.descendant(of: groceriesTile, matching: find.byIcon(Icons.edit_outlined)));
    await pumpFrames(tester, 500);
    expect(find.widgetWithText(AppBar, 'Edit Expense'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Weekly Groceries'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Weekly Groceries Edited');
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '50.00');
    await pickDropdown(tester, 'Transport');
    await tapFinder(tester, find.widgetWithText(FilledButton, 'Save'), 700);

    final expensesAfterEdit = container.read(expenseListProvider).value!;
    expect(expensesAfterEdit.length, 6);
    expect(expensesAfterEdit.where((e) => e.title == 'Weekly Groceries Edited').length, 1);
    expect(find.text('Weekly Groceries'), findsNothing);
    expect(find.text('Weekly Groceries Edited'), findsOneWidget);
    expect(container.read(totalAmountProvider), closeTo(160.48, 0.001));
    expect(container.read(totalSpentForBudgetedCategoriesProvider), closeTo(65.00, 0.001));

    final editedTile = listTileOfText('Weekly Groceries Edited');
    await tester.ensureVisible(editedTile);
    await pumpFrames(tester, 300);
    await tester.tap(find.descendant(of: editedTile, matching: find.byIcon(Icons.delete_outline)));
    await pumpFrames(tester, 500);

    expect(container.read(expenseListProvider).value!.length, 5);
    expect(find.text('Weekly Groceries Edited'), findsNothing);
    expect(container.read(totalAmountProvider), closeTo(110.48, 0.001));

    await tester.pageBack();
    await pumpFrames(tester, 500);
    expect(find.text('Net Balance'), findsOneWidget);
    expect(container.read(totalAmountProvider), closeTo(110.48, 0.001));

    await tapNav(tester, 'Report');
    await pumpFrames(tester, 1000);
    expect(find.text('Spending Overview'), findsOneWidget);
    expect(container.read(reportExpenseTotalProvider), closeTo(110.48, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('complete income flow: Add Income quick action, mini stat list, edit/delete, report income tab', (tester) async {
    await pumpApp(tester);
    final container = containerOf(tester);

    await tapFinder(tester, find.text('Add Income'), 500);
    expect(find.widgetWithText(AppBar, 'Add Income'), findsOneWidget);
    expect(find.byType(IncomeFormScreen), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Monthly Salary');
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '2500');
    await pickDropdown(tester, 'Salary');
    await tapFinder(tester, find.widgetWithText(FilledButton, 'Save'), 1700);

    expect(container.read(incomeListProvider).value!.length, 1);
    expect(container.read(totalIncomeProvider), 2500);
    expect(container.read(netBalanceProvider), closeTo(2500 - 45.48, 0.001));
    expect(find.textContaining('2,454.52'), findsWidgets);

    await tapFinder(tester, find.text('Income'), 500);
    expect(find.byType(IncomeScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Income'), findsOneWidget);
    expect(find.text('Monthly Salary'), findsOneWidget);

    final salaryTile = listTileOfText('Monthly Salary');
    await tester.tap(find.descendant(of: salaryTile, matching: find.byIcon(Icons.edit_outlined)));
    await pumpFrames(tester, 500);
    expect(find.widgetWithText(AppBar, 'Edit Income'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '3000');
    await tapFinder(tester, find.widgetWithText(FilledButton, 'Save'), 700);

    expect(container.read(incomeListProvider).value!.length, 1);
    expect(container.read(totalIncomeProvider), 3000);
    expect(find.textContaining('3,000.00'), findsWidgets);

    await tapFinder(tester, find.byType(FloatingActionButton), 500);
    expect(find.widgetWithText(AppBar, 'Add Income'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Bonus');
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '500');
    await pickDropdown(tester, 'Gift');
    await tapFinder(tester, find.widgetWithText(FilledButton, 'Save'), 700);

    expect(container.read(incomeListProvider).value!.length, 2);
    expect(container.read(totalIncomeProvider), 3500);
    expect(container.read(netBalanceProvider), closeTo(3500 - 45.48, 0.001));

    await tester.pageBack();
    await pumpFrames(tester, 500);
    await tapNav(tester, 'Report');
    await tapFinder(tester, find.text('Income'), 500);

    expect(container.read(reportTabProvider), 'Income');
    expect(find.text('Income Overview'), findsOneWidget);
    expect(find.text('Total Income'), findsWidgets);
    expect(find.text('Income Breakdown'), findsOneWidget);
    expect(find.text('Salary'), findsWidgets);
    expect(find.text('Gift'), findsOneWidget);
    expect(find.textContaining('3,500.00'), findsWidgets);
    expect(find.text('Top Source'), findsOneWidget);

    await tapNav(tester, 'Home');
    await tapFinder(tester, find.text('Income'), 500);
    final bonusTile = listTileOfText('Bonus');
    await tester.ensureVisible(bonusTile);
    await pumpFrames(tester, 300);
    await tester.tap(find.descendant(of: bonusTile, matching: find.byIcon(Icons.delete_outline)));
    await pumpFrames(tester, 500);
    expect(container.read(incomeListProvider).value!.length, 1);
    expect(container.read(totalIncomeProvider), 3000);

    final remainingTile = listTileOfText('Monthly Salary');
    await tester.ensureVisible(remainingTile);
    await pumpFrames(tester, 300);
    await tester.tap(find.descendant(of: remainingTile, matching: find.byIcon(Icons.delete_outline)));
    await pumpFrames(tester, 500);
    expect(container.read(totalIncomeProvider), 0);
    expect(container.read(netBalanceProvider), closeTo(-45.48, 0.001));

    await tester.pageBack();
    await pumpFrames(tester, 500);
    await tapNav(tester, 'Report');
    await pumpFrames(tester, 600);
    expect(find.text('No income in this period'), findsOneWidget);
    await tapFinder(tester, find.widgetWithText(ElevatedButton, 'Add Income'), 500);
    expect(find.byType(IncomeFormScreen), findsOneWidget);
    await tester.pageBack();
    await pumpFrames(tester, 500);
    expect(tester.takeException(), isNull);
  });

  testWidgets('report period filters, month/year picker, percentages and empty states', (tester) async {
    await pumpApp(tester);
    final container = containerOf(tester);

    final now = DateTime.now();
    final otherMonth = DateTime(now.year, now.month == 1 ? 2 : 1, 10);
    final otherMonthShort = otherMonth.month == 2 ? 'Feb' : 'Jan';

    final expenses = container.read(expenseListProvider.notifier);
    final initialIds = container.read(expenseListProvider).value!.map((e) => e.id).toList();
    for (final id in initialIds) {
      await runTimed(tester, () => expenses.deleteExpense(id), 100);
    }
    await runTimed(tester, () => expenses.addExpense(title: 'Today Meal', amount: 100, category: 'Food', date: now), 100);
    await runTimed(tester, () => expenses.addExpense(title: 'Other Month Trip', amount: 50, category: 'Transport', date: otherMonth), 100);
    await runTimed(
      tester,
      () => expenses.addExpense(title: 'Last Year Bill', amount: 200, category: 'Bills', date: DateTime(now.year - 1, now.month, now.day)),
      100,
    );
    container.read(incomeListProvider.notifier);
    await pumpFrames(tester, 600);
    await runTimed(
      tester,
      () => container.read(incomeListProvider.notifier).addIncome(
            title: 'Year Income',
            amount: 800,
            category: 'Salary',
            date: now,
          ),
      100,
    );
    await pumpFrames(tester, 300);

    await tapNav(tester, 'Report');
    await pumpFrames(tester, 1000);

    expect(container.read(reportPeriodProvider), ReportPeriod.month);
    expect(container.read(reportExpenseTotalProvider), closeTo(100, 0.001));
    expect(find.text('Total Spending'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);
    expect(find.text('100%'), findsOneWidget);

    await tapFinder(tester, find.text('This Week'), 600);
    expect(container.read(reportPeriodProvider), ReportPeriod.week);
    expect(find.text('This week'), findsOneWidget);
    expect(container.read(reportExpenseTotalProvider), closeTo(100, 0.001));

    await tapFinder(tester, find.text('This Year'), 600);
    expect(container.read(reportPeriodProvider), ReportPeriod.year);
    expect(container.read(reportExpenseTotalProvider), closeTo(150, 0.001));
    expect(container.read(reportExpenseCategoryTotalsProvider)['Food'], 100);
    expect(container.read(reportExpenseCategoryTotalsProvider)['Transport'], 50);
    expect(container.read(reportHighestExpenseCategoryProvider), 'Food');
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('2'), findsWidgets);

    await tapFinder(tester, find.text('This Month'), 500);
    await tapFinder(tester, find.byIcon(Icons.calendar_month_outlined), 400);
    expect(find.text('Select month'), findsOneWidget);
    await tapFinder(tester, find.text(otherMonthShort), 200);
    await tapFinder(tester, find.text('Apply'), 600);
    expect(container.read(reportMonthProvider).month, otherMonth.month);
    expect(container.read(reportMonthProvider).year, otherMonth.year);
    expect(container.read(reportExpenseTotalProvider), closeTo(50, 0.001));
    expect(find.text('Transport'), findsWidgets);

    await tapFinder(tester, find.byIcon(Icons.calendar_month_outlined), 400);
    await tapFinder(tester, find.byIcon(Icons.chevron_left), 200);
    await tapFinder(tester, find.text('Jun'), 200);
    await tapFinder(tester, find.text('Apply'), 600);

    expect(container.read(reportMonthProvider).year, now.year - 1);
    expect(container.read(reportExpenseTotalProvider), 0);
    expect(find.text('No expenses in this period.'), findsOneWidget);
    expect(find.text('No expense categories to show for this period.'), findsOneWidget);
    expect(find.text('None'), findsWidgets);

    container.read(reportMonthProvider.notifier).setMonth(now);
    await pumpFrames(tester, 500);

    await tapFinder(tester, find.text('Income'), 500);
    expect(container.read(reportIncomeTotalProvider), 800);
    expect(find.text('Income Breakdown'), findsOneWidget);
    expect(find.text('Top Source'), findsOneWidget);

    await tapFinder(tester, find.text('This Week'), 500);
    await tapFinder(tester, find.text('This Year'), 500);
    expect(container.read(reportIncomeTotalProvider), 800);
    expect(tester.takeException(), isNull);
  });

  testWidgets('savings goals CRUD, add money, completion and separation from income/expenses', (tester) async {
    await pumpApp(tester);
    final container = containerOf(tester);

    await tapNav(tester, 'Plan');
    await tapFinder(tester, find.text('Goals'), 500);
    expect(find.text('Start your first savings goal'), findsOneWidget);

    final expensesBefore = container.read(totalAmountProvider);
    final incomeBefore = container.read(totalIncomeProvider);
    final netBefore = container.read(netBalanceProvider);

    await tapFinder(tester, find.text('Add goal'), 500);
    expect(find.widgetWithText(AppBar, 'Add Savings Goal'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Goal name'), 'Emergency Fund');
    await tester.enterText(find.widgetWithText(TextFormField, 'Target amount'), '1000');
    await tester.enterText(find.widgetWithText(TextFormField, 'Saved amount'), '200');
    await tapFinder(tester, find.text('Create Goal'), 1200);

    var goals = container.read(savingsGoalListProvider).value!;
    expect(goals.length, 1);
    expect(goals.single.savedAmount, 200);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('Remaining: \$800.00'), findsOneWidget);

    await tapFinder(tester, find.widgetWithText(TextButton, 'Add money'), 400);
    expect(find.text('Add money to Emergency Fund'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount to add'), '300');
    await tapFinder(tester, find.widgetWithText(ElevatedButton, 'Save'), 1200);

    goals = container.read(savingsGoalListProvider).value!;
    expect(goals.single.savedAmount, 500);
    expect(goals.single.progress, closeTo(0.5, 0.001));
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Remaining: \$500.00'), findsOneWidget);
    expect(container.read(totalAmountProvider), expensesBefore);
    expect(container.read(totalIncomeProvider), incomeBefore);
    expect(container.read(netBalanceProvider), netBefore);

    await tapFinder(tester, find.widgetWithText(TextButton, 'Add money'), 400);
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount to add'), '500');
    await tapFinder(tester, find.widgetWithText(ElevatedButton, 'Save'), 1200);

    goals = container.read(savingsGoalListProvider).value!;
    expect(goals.single.isCompleted, isTrue);
    expect(find.text('Goal reached! Amazing job celebrating your progress.'), findsOneWidget);
    final addMoneyButton = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Add money'));
    expect(addMoneyButton.onPressed, isNull);

    await tapFinder(tester, find.byTooltip('Update saved amount'), 400);
    await tester.enterText(find.widgetWithText(TextFormField, 'New saved total'), '600');
    await tapFinder(tester, find.widgetWithText(ElevatedButton, 'Save'), 1200);
    expect(container.read(savingsGoalListProvider).value!.single.savedAmount, 600);
    expect(container.read(savingsGoalListProvider).value!.single.isCompleted, isFalse);

    await tapFinder(tester, find.byTooltip('Edit goal'), 500);
    expect(find.widgetWithText(AppBar, 'Edit Savings Goal'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Goal name'), 'New Car Fund');
    await tester.enterText(find.widgetWithText(TextFormField, 'Target amount'), '2000');
    await tapFinder(tester, find.text('Save Changes'), 1200);

    goals = container.read(savingsGoalListProvider).value!;
    expect(goals.length, 1);
    expect(goals.single.name, 'New Car Fund');
    expect(goals.single.targetAmount, 2000);

    await tapFinder(tester, find.byTooltip('Delete goal'), 1200);
    expect(container.read(savingsGoalListProvider).value, isEmpty);
    expect(find.text('Start your first savings goal'), findsOneWidget);
    expect(container.read(totalAmountProvider), expensesBefore);
    expect(container.read(totalIncomeProvider), incomeBefore);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings currency, theme, profile, notifications, privacy and app info integration', (tester) async {
    await pumpApp(tester);
    final container = containerOf(tester);

    await tapNav(tester, 'Settings');
    expect(container.read(userProfileProvider).displayName, 'Expense Tracker User');
    expect(find.text('Expense Tracker User'), findsOneWidget);

    await tapFinder(tester, find.text('Edit'), 500);
    expect(find.widgetWithText(AppBar, 'Edit Profile'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Amina');
    await tester.enterText(find.byType(TextFormField).at(1), 'amina@example.com');
    await tapFinder(tester, find.text('Save Profile'), 1000);
    expect(container.read(userProfileProvider).displayName, 'Amina');
    expect(container.read(userProfileProvider).email, 'amina@example.com');
    if (find.widgetWithText(AppBar, 'Edit Profile').evaluate().isNotEmpty) {
      await tester.pageBack();
      await pumpFrames(tester, 800);
    }
    expect(find.widgetWithText(AppBar, 'Settings'), findsNothing);
    expect(find.text('Amina'), findsOneWidget);

    await tapFinder(tester, find.text('Display currency'), 400);
    expect(find.text('Choose currency'), findsOneWidget);
    await tapFinder(tester, find.text('Euro'), 400);
    expect(container.read(currencyProvider), AppCurrency.eur);

    await tapNav(tester, 'Home');
    expect(find.textContaining('€'), findsWidgets);
    expect(container.read(totalAmountProvider), closeTo(45.48, 0.001));

    await tester.tap(find.byType(FloatingActionButton));
    await pumpFrames(tester, 500);
    expect(find.text('€'), findsWidgets);
    await tapFinder(tester, find.text('Cancel'), 400);

    await tapNav(tester, 'Settings');
    await tapFinder(tester, find.text('Display currency'), 400);
    await tapFinder(tester, find.text('Ethiopian Birr'), 400);
    expect(container.read(currencyProvider), AppCurrency.etb);
    await tapNav(tester, 'Home');
    expect(find.textContaining('Br '), findsWidgets);

    await tapNav(tester, 'Settings');
    await tapFinder(tester, find.text('Display currency'), 400);
    await tapFinder(tester, find.text('US Dollar'), 400);
    expect(container.read(currencyProvider), AppCurrency.usd);

    await tapFinder(tester, find.text('Dark'), 500);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    for (final tab in ['Home', 'Report', 'Plan', 'Settings']) {
      await tapNav(tester, tab);
      final element = tester.element(find.byType(Scaffold).first);
      expect(Theme.of(element).brightness, Brightness.dark, reason: '$tab dark theme');
      expect(tester.takeException(), isNull);
    }
    await tapFinder(tester, find.text('Light'), 500);
    expect(container.read(themeModeProvider), ThemeMode.light);

    final budgetSwitchBefore = container.read(notificationPreferencesProvider).budgetLimitAlerts;
    final switchFinder = find.byType(Switch).first;
    await tapFinder(tester, switchFinder, 300);
    expect(container.read(notificationPreferencesProvider).budgetLimitAlerts, !budgetSwitchBefore);

    await tapFinder(tester, find.text('Privacy'), 500);
    expect(find.textContaining('Expense Tracker does not connect to an account'), findsOneWidget);
    expect(find.textContaining('FISCUS'), findsNothing);
    await tester.pageBack();
    await pumpFrames(tester, 500);

    await tapFinder(tester, find.text('App Information'), 500);
    expect(find.text('Expense Tracker'), findsWidgets);
    expect(find.text('Take control of your money.'), findsWidgets);
    expect(find.text('1.0.0+1'), findsOneWidget);
    expect(find.textContaining('FISCUS'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final size in const <Size>[Size(320, 800), Size(375, 812), Size(1200, 900)]) {
    testWidgets('responsive full-app sweep at ${size.width.toInt()}px in light and dark themes', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const ExpenseTrackerApp(),
        ),
      );
      await pumpFrames(tester, 1300);

      final now = DateTime.now();
      container.read(expenseListProvider.notifier);
      container.read(incomeListProvider.notifier);
      container.read(budgetListProvider.notifier);
      container.read(savingsGoalListProvider.notifier);
      await pumpFrames(tester, 900);

      final expenseNotifier = container.read(expenseListProvider.notifier);
      final incomeNotifier = container.read(incomeListProvider.notifier);
      final budgetNotifier = container.read(budgetListProvider.notifier);
      final goalNotifier = container.read(savingsGoalListProvider.notifier);

      await runTimed(
        tester,
        () => expenseNotifier.addExpense(
          title: 'Annual international travel and health insurance renewal',
          amount: 123456.78,
          category: 'Health',
          date: now,
        ),
        100,
      );
      await runTimed(
        tester,
        () => expenseNotifier.addExpense(
          title: 'Transport pass',
          amount: 40,
          category: 'Transport',
          date: now,
        ),
        100,
      );
      await runTimed(
        tester,
        () => incomeNotifier.addIncome(
          title: 'Quarterly consulting retainer from international client',
          amount: 98765.43,
          category: 'Freelance',
          date: now,
        ),
        100,
      );
      await runTimed(
        tester,
        () => budgetNotifier.addBudget(
          Budget(id: 'b-food', category: 'Food', monthlyLimit: 200, month: now, createdDate: now),
        ),
        350,
      );
      await runTimed(
        tester,
        () => budgetNotifier.addBudget(
          Budget(id: 'b-health', category: 'Health', monthlyLimit: 100, month: now, createdDate: now),
        ),
        350,
      );
      await runTimed(
        tester,
        () => budgetNotifier.addBudget(
          Budget(id: 'b-transport', category: 'Transport', monthlyLimit: 50, month: now, createdDate: now),
        ),
        350,
      );
      await runTimed(
        tester,
        () => goalNotifier.addGoal(
          SavingsGoal(
            id: 'g-long',
            name: 'Emergency Fund for Unforeseen Global Adventures',
            targetAmount: 50000,
            savedAmount: 15000,
            createdDate: now,
          ),
        ),
        350,
      );
      await runTimed(
        tester,
        () => goalNotifier.addGoal(
          SavingsGoal(
            id: 'g-done',
            name: 'Vacation',
            targetAmount: 1000,
            savedAmount: 1000,
            createdDate: now,
          ),
        ),
        350,
      );
      await pumpFrames(tester, 400);

      for (final mode in const [ThemeMode.light, ThemeMode.dark]) {
        container.read(themeModeProvider.notifier).setThemeMode(mode);
        await pumpFrames(tester, 600);
        final label = '${size.width.toInt()}px $mode';

        expectNoFlutterExceptions(tester, '$label Home top');
        expect(find.text('Expense Tracker', skipOffstage: false), findsWidgets);
        expect(find.textContaining('FISCUS'), findsNothing);

        await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
        await pumpFrames(tester, 300);
        expectNoFlutterExceptions(tester, '$label Home scrolled');
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 800));
        await pumpFrames(tester, 300);

        await tapNav(tester, 'Report');
        expectNoFlutterExceptions(tester, '$label Report Expenses');
        await tapFinder(tester, find.text('Income'), 500);
        expectNoFlutterExceptions(tester, '$label Report Income');
        await tapFinder(tester, find.text('This Year'), 400);
        expectNoFlutterExceptions(tester, '$label Report Year');
        await tapFinder(tester, find.byIcon(Icons.calendar_month_outlined, skipOffstage: false), 400);
        expect(find.text('Select month'), findsOneWidget);
        expectNoFlutterExceptions(tester, '$label Report month dialog');
        await tapFinder(tester, find.text('Cancel'), 400);

        await tapNav(tester, 'Plan');
        expectNoFlutterExceptions(tester, '$label Plan Budgets');
        await tapFinder(tester, find.text('Goals'), 500);
        expectNoFlutterExceptions(tester, '$label Plan Goals');
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await pumpFrames(tester, 300);
        expectNoFlutterExceptions(tester, '$label Plan Goals scrolled');

        await tapFinder(tester, find.widgetWithText(TextButton, 'Add money').first, 400);
        expect(find.textContaining('Add money to'), findsOneWidget);
        expectNoFlutterExceptions(tester, '$label Add money dialog');
        await tapFinder(tester, find.text('Cancel').last, 400);

        await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
        await pumpFrames(tester, 500);

        const monthNames = [
          'January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December'
        ];
        await tapFinder(tester, find.text('${monthNames[now.month - 1]} ${now.year}'), 400);
        expect(find.text('Select month'), findsOneWidget);
        expectNoFlutterExceptions(tester, '$label Plan month dialog');
        await tapFinder(tester, find.text('Cancel').last, 400);

        await tapNav(tester, 'Settings');
        expectNoFlutterExceptions(tester, '$label Settings top');
        await tapFinder(tester, find.text('Display currency'), 400);
        expect(find.text('Choose currency'), findsOneWidget);
        expectNoFlutterExceptions(tester, '$label Currency sheet');
        await tapFinder(tester, find.text('Ethiopian Birr'), 500);
        expectNoFlutterExceptions(tester, '$label Settings ETB');

        Future<void> pushAndCheck(Widget screen, String name) async {
          final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
          navigator.push(MaterialPageRoute<void>(builder: (_) => screen)).ignore();
          await pumpFrames(tester, 700);
          expectNoFlutterExceptions(tester, '$label $name');
          await tester.pageBack();
          await pumpFrames(tester, 600);
        }

        final seededExpenses = container.read(expenseListProvider).value!;
        final healthExpense = seededExpenses.firstWhere((e) => e.category == 'Health');
        final seededIncome = container.read(incomeListProvider).value!.single;
        final healthBudget = (container.read(budgetListProvider).value!)
            .firstWhere((b) => b.category == 'Health');
        final seededGoal = (container.read(savingsGoalListProvider).value!)
            .firstWhere((g) => g.id == 'g-long');

        await pushAndCheck(const TransactionsScreen(), 'Transactions ETB');
        await pushAndCheck(const IncomeScreen(), 'Income list ETB');
        await pushAndCheck(const ExpenseFormScreen(), 'Expense add form ETB');
        await pushAndCheck(ExpenseFormScreen(expense: healthExpense), 'Expense edit form ETB');
        await pushAndCheck(const IncomeFormScreen(), 'Income add form ETB');
        await pushAndCheck(IncomeFormScreen(income: seededIncome), 'Income edit form ETB');
        await pushAndCheck(BudgetFormScreen(budget: healthBudget), 'Budget edit form ETB');
        await pushAndCheck(SavingsGoalFormScreen(goal: seededGoal), 'Goal edit form ETB');

        await tapNav(tester, 'Home');
        expectNoFlutterExceptions(tester, '$label Home ETB');
        await tapNav(tester, 'Report');
        await tapFinder(tester, find.text('Income'), 500);
        expectNoFlutterExceptions(tester, '$label Report Income ETB');
        await tapNav(tester, 'Plan');
        await tapFinder(tester, find.text('Goals'), 500);
        expectNoFlutterExceptions(tester, '$label Plan Goals ETB');

        container.read(currencyProvider.notifier).setCurrency(AppCurrency.usd);
        await pumpFrames(tester, 500);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
