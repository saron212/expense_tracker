import 'package:expense_tracker/features/budgets/models/budget.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/budget_providers.dart';
import 'package:expense_tracker/features/budgets/presentation/screens/plan_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/home_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/transactions_screen.dart';
import 'package:expense_tracker/features/settings/models/app_currency.dart';
import 'package:expense_tracker/features/settings/presentation/screens/app_info_screen.dart';
import 'package:expense_tracker/features/settings/presentation/screens/edit_profile_screen.dart';
import 'package:expense_tracker/features/settings/presentation/screens/privacy_info_screen.dart';
import 'package:expense_tracker/features/settings/presentation/screens/settings_screen.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';
import 'package:expense_tracker/features/settings/theme/fiscus_theme.dart';
import 'package:expense_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatCurrency formats supported symbols without changing numeric values', () {
    expect(formatCurrency(1234.5, AppCurrency.usd), r'$1,234.50');
    expect(formatCurrency(1234.5, AppCurrency.etb), 'Br 1,234.50');
    expect(formatCurrency(1234.5, AppCurrency.eur), '\u20ac1,234.50');
    expect(formatCurrency(1234.5, AppCurrency.gbp), '\u00a31,234.50');
    expect(formatCurrency(50, AppCurrency.etb, sign: '+'), '+Br 50.00');
  });

  testWidgets('currency selection updates amounts across screens immediately', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    Widget wrap(Widget child) => UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildFiscusLightTheme(),
            darkTheme: buildFiscusDarkTheme(),
            home: Scaffold(body: child),
          ),
        );

    await tester.pumpWidget(wrap(HomeScreen(
      onAddExpense: () {},
      onAddIncome: () {},
      onOpenReports: () {},
      onOpenPlan: () {},
    )));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await container.read(expenseListProvider.notifier).addExpense(
            title: 'Coffee',
            amount: 1234.5,
            category: 'Food',
            date: DateTime.now(),
          );
    });
    await tester.pumpAndSettle();

    expect(find.textContaining(r'$1,234.50'), findsWidgets);
    expect(find.textContaining('\u20ac1,234.50'), findsNothing);

    container.read(currencyProvider.notifier).setCurrency(AppCurrency.etb);
    await tester.pumpAndSettle();
    expect(find.textContaining('Br 1,234.50'), findsWidgets);

    await tester.pumpWidget(wrap(const TransactionsScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Br 1,234.50'), findsWidgets);

    await tester.pumpWidget(wrap(const ExpenseFormScreen()));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate((w) => w is Text && w.data == 'Br '),
      findsWidgets,
    );

    container.read(currencyProvider.notifier).setCurrency(AppCurrency.eur);
    await tester.pumpWidget(wrap(const PlanScreen()));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    await tester.runAsync(() async {
      await container.read(budgetListProvider.notifier).addBudget(
            Budget(
              id: 'b-eur',
              category: 'Food',
              monthlyLimit: 100,
              month: DateTime(now.year, now.month),
              createdDate: now,
            ),
          );
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('\u20ac100.00'), findsWidgets);
  });

  testWidgets('theme mode switches app between light and dark themes', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ExpenseTrackerApp()));
    await tester.pumpAndSettle();

    var materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);

    final container = ProviderScope.containerOf(tester.element(find.byType(ExpenseTrackerApp)));
    container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();

    materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    final brightness = Theme.of(tester.element(find.byType(Scaffold).first)).brightness;
    expect(brightness, Brightness.dark);
  });

  testWidgets('profile editing validates and updates profile', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: EditProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(EditProfileScreen)));

    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();
    expect(container.read(userProfileProvider).displayName, 'Expense Tracker User');

    await tester.enterText(find.byType(TextFormField).at(0), 'Mina');
    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();
    expect(container.read(userProfileProvider).email, 'No email added yet');

    await tester.enterText(find.byType(TextFormField).at(1), 'mina@example.com');
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();

    final profile = container.read(userProfileProvider);
    expect(profile.displayName, 'Mina');
    expect(profile.email, 'mina@example.com');
  });

  testWidgets('notification preferences toggles update provider state', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    expect(container.read(notificationPreferencesProvider).budgetLimitAlerts, isTrue);
    expect(container.read(notificationPreferencesProvider).weeklySpendingSummaries, isFalse);

    await tester.ensureVisible(find.byType(Switch).at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).at(0));
    await tester.pumpAndSettle();
    expect(container.read(notificationPreferencesProvider).budgetLimitAlerts, isFalse);

    await tester.ensureVisible(find.byType(Switch).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).at(2));
    await tester.pumpAndSettle();
    expect(container.read(notificationPreferencesProvider).weeklySpendingSummaries, isTrue);
  });

  testWidgets('currency bottom sheet updates selected currency', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)));
    await tester.tap(find.text('Display currency'));
    await tester.pumpAndSettle();

    expect(find.text('Choose currency'), findsOneWidget);
    await tester.tap(find.text('Ethiopian Birr'));
    await tester.pumpAndSettle();

    expect(container.read(currencyProvider), AppCurrency.etb);
  });

  testWidgets('app info shows app name and version', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AppInfoScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Expense Tracker'), findsWidgets);
    expect(find.text('1.0.0+1'), findsOneWidget);
  });

  testWidgets('settings screen renders at 320px in light and dark without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            return MaterialApp(
              theme: buildFiscusLightTheme(),
              darkTheme: buildFiscusDarkTheme(),
              themeMode: ref.watch(themeModeProvider),
              home: const SettingsScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Display currency'), findsOneWidget);
    expect(tester.takeException(), isNull);

    container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings sub-screens render at 320px in dark mode without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final screen in const <Widget>[
      EditProfileScreen(),
      PrivacyInfoScreen(),
      AppInfoScreen(),
    ]) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildFiscusDarkTheme(),
            home: screen,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
