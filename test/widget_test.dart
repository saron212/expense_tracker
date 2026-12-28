import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:expense_tracker/main.dart';

void main() {
  testWidgets('Home dashboard loads and shows core finance sections',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ExpenseTrackerApp()));

    expect(find.text('Home'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Net Balance'), findsOneWidget);
    expect(find.text('Monthly Spending'), findsOneWidget);
    expect(find.text('Recent Transactions'), findsOneWidget);
    expect(find.text('Spotify Premium'), findsOneWidget);
    expect(find.text('Add Income'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsWidgets);
  });
}
