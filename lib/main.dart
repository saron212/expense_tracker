import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/expenses/presentation/screens/app_shell.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';
import 'package:expense_tracker/features/settings/theme/fiscus_theme.dart';

void main() {
  runApp(const ProviderScope(child: ExpenseTrackerApp()));
}

class ExpenseTrackerApp extends ConsumerWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: buildFiscusLightTheme(),
      darkTheme: buildFiscusDarkTheme(),
      themeMode: themeMode,
      home: const AppShell(),
    );
  }
}
