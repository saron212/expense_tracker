import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/budgets/presentation/providers/budget_providers.dart';
import 'package:expense_tracker/features/budgets/presentation/screens/plan_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/home_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/report_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/income/presentation/screens/income_form_screen.dart';
import 'package:expense_tracker/features/settings/presentation/screens/settings_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _openAddExpense() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const ExpenseFormScreen(),
      ),
    );
  }

  Future<void> _openAddIncome() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const IncomeFormScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        onAddExpense: _openAddExpense,
        onAddIncome: _openAddIncome,
        onOpenReports: () => _onItemTapped(1),
        onOpenPlan: () {
          ref.read(planTabProvider.notifier).setTab('Budgets');
          _onItemTapped(2);
        },
      ),
      const ReportScreen(),
      const PlanScreen(),
      const SettingsScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;
        final content = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
        );

        return Scaffold(
          backgroundColor: context.palette.background,
          body: SafeArea(child: content),
          floatingActionButton: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.92, end: 1.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: SizedBox(
              height: 64,
              width: 64,
              child: FloatingActionButton(
                onPressed: _openAddExpense,
                shape: const CircleBorder(),
                elevation: 6,
                backgroundColor: AppColors.darkCharcoal,
                child: const Icon(Icons.add, color: Colors.white, size: 30),
              ),
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: BottomAppBar(
            color: context.palette.surface,
            elevation: 10,
            shadowColor: context.palette.shadow,
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            padding: EdgeInsets.symmetric(horizontal: isWide ? 48 : 8),
            child: SizedBox(
              height: 68,
              child: Row(
                children: [
                  _NavItem(
                    label: 'Home',
                    icon: Icons.home_rounded,
                    selected: _selectedIndex == 0,
                    onTap: () => _onItemTapped(0),
                  ),
                  _NavItem(
                    label: 'Report',
                    icon: Icons.pie_chart_rounded,
                    selected: _selectedIndex == 1,
                    onTap: () => _onItemTapped(1),
                  ),
                  const Expanded(child: SizedBox()),
                  _NavItem(
                    label: 'Plan',
                    icon: Icons.track_changes_rounded,
                    selected: _selectedIndex == 2,
                    onTap: () => _onItemTapped(2),
                  ),
                  _NavItem(
                    label: 'Settings',
                    icon: Icons.settings_rounded,
                    selected: _selectedIndex == 3,
                    onTap: () => _onItemTapped(3),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.palette.ink : context.palette.secondaryText;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


