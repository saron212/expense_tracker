import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/expenses/models/expense.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/screens/transactions_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/category_icon.dart';
import 'package:expense_tracker/features/income/presentation/providers/income_providers.dart';
import 'package:expense_tracker/features/income/presentation/screens/income_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onOpenReports;
  final VoidCallback onOpenPlan;

  const HomeScreen({
    super.key,
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onOpenReports,
    required this.onOpenPlan,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  List<DateTime> get _monthOptions {
    final now = DateTime.now();
    return List<DateTime>.generate(6, (index) {
      final date = DateTime(now.year, now.month - (5 - index));
      return DateTime(date.year, date.month);
    });
  }

  String _monthLabel(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _shortMonth(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[date.month - 1];
  }

  String _formatDateTime(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final amPm = date.hour >= 12 ? 'PM' : 'AM';
    return '${months[date.month - 1]} ${date.day}, ${date.year} · $hour:$minute $amPm';
  }

  List<Expense> _expensesForMonth(List<Expense> expenses, DateTime month) {
    return expenses
        .where((expense) =>
            expense.date.year == month.year && expense.date.month == month.month)
        .toList();
  }

  double _sumExpenses(List<Expense> expenses) {
    double total = 0;
    for (final expense in expenses) {
      total += expense.amount;
    }
    return total;
  }

  List<double> _lastSixMonthTotals(List<Expense> expenses) {
    final now = DateTime.now();
    return List<double>.generate(6, (index) {
      final month = DateTime(now.year, now.month - (5 - index));
      return _sumExpenses(_expensesForMonth(expenses, month));
    });
  }

  Future<void> _openEditExpense(Expense expense) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ExpenseFormScreen(expense: expense),
      ),
    );
  }

  void _openTransactions() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const TransactionsScreen()),
    );
  }

  void _openIncome() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const IncomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expenseListProvider);
    final totalExpenses = ref.watch(totalAmountProvider);
    final totalIncome = ref.watch(totalIncomeProvider);
    final netBalance = ref.watch(netBalanceProvider);

    return expensesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              Text(
                'Could not load expenses: $error',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.palette.secondaryText),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => ref.read(expenseListProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      data: (expenses) {
        final monthExpenses = _expensesForMonth(expenses, _selectedMonth);
        final monthTotal = _sumExpenses(monthExpenses);
        final recentExpenses = List<Expense>.from(expenses)
          ..sort((a, b) => b.date.compareTo(a.date));
        final visibleExpenses = recentExpenses.take(4).toList();
        final chartTotals = _lastSixMonthTotals(expenses);
        final chartMonths = _monthOptions;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _AnimatedEntry(
                delay: 0,
                child: _BalanceCard(
                  netBalance: netBalance,
                  totalIncome: totalIncome,
                  totalExpenses: totalExpenses,
                  onAdd: widget.onAddExpense,
                  onOpenIncome: _openIncome,
                  onOpenExpenses: _openTransactions,
                ),
              ),
              const SizedBox(height: 28),
              _AnimatedEntry(
                delay: 80,
                child: _QuickActions(
                  onAddExpense: widget.onAddExpense,
                  onAddIncome: widget.onAddIncome,
                  onReports: widget.onOpenReports,
                  onBudgets: widget.onOpenPlan,
                ),
              ),
              const SizedBox(height: 28),
              _AnimatedEntry(
                delay: 140,
                child: _MonthlySpendingCard(
                  monthLabel: _monthLabel(_selectedMonth),
                  monthTotal: monthTotal,
                  selectedMonth: _selectedMonth,
                  monthOptions: chartMonths,
                  chartTotals: chartTotals,
                  shortMonth: _shortMonth,
                  onMonthChanged: (month) {
                    if (month != null) {
                      setState(() {
                        _selectedMonth = DateTime(month.year, month.month);
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),
              _AnimatedEntry(
                delay: 200,
                child: _BudgetPreviewCard(onOpenPlan: widget.onOpenPlan),
              ),
              const SizedBox(height: 28),
              _AnimatedEntry(
                delay: 260,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: context.palette.ink,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _openTransactions,
                      child: Text(
                        'See All',
                        style: TextStyle(
                          color: context.palette.secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (visibleExpenses.isEmpty)
                _AnimatedEntry(
                  delay: 320,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: context.palette.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: context.palette.shadow, blurRadius: 16, offset: Offset(0, 6)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.dustyRose),
                        SizedBox(height: 12),
                        Text(
                          'No transactions yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: context.palette.ink),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Add an expense to see it here.',
                          style: TextStyle(color: context.palette.secondaryText),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...List<Widget>.generate(visibleExpenses.length, (index) {
                  final expense = visibleExpenses[index];
                  return _AnimatedEntry(
                    delay: 320 + (index * 70),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TransactionRow(
                        expense: expense,
                        dateLabel: _formatDateTime(expense.date),
                        onEdit: () => _openEditExpense(expense),
                        onDelete: () {
                          ref.read(expenseListProvider.notifier).deleteExpense(expense.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Expense deleted')),
                          );
                        },
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: AppColors.darkCharcoal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Expense Tracker',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: context.palette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Take control of your money.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: context.palette.secondaryText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: context.palette.surfaceAlt,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.dustyRose),
              ),
              child: Icon(Icons.person_outline_rounded, color: context.palette.ink),
            ),
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.blushPink,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.palette.background, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AnimatedEntry extends StatelessWidget {
  final int delay;
  final Widget child;

  const _AnimatedEntry({required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final t = ((value - (delay / (450 + delay))).clamp(0.0, 1.0));
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 18),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  final double netBalance;
  final double totalIncome;
  final double totalExpenses;
  final VoidCallback onAdd;
  final VoidCallback onOpenIncome;
  final VoidCallback onOpenExpenses;

  const _BalanceCard({
    required this.netBalance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.onAdd,
    required this.onOpenIncome,
    required this.onOpenExpenses,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.balanceGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: context.palette.shadow, blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Net Balance',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.secondaryText,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.lightCream.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'This month',
                  style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: netBalance),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    money(value),
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkCharcoal,
                      height: 1.1,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          Text(
            'Total Income minus Total Expenses',
            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _BalanceMiniStat(
                  label: 'Income',
                  amount: totalIncome,
                  icon: Icons.arrow_downward_rounded,
                  onTap: onOpenIncome,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BalanceMiniStat(
                  label: 'Expenses',
                  amount: totalExpenses,
                  icon: Icons.arrow_upward_rounded,
                  onTap: onOpenExpenses,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.darkCharcoal,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceMiniStat extends ConsumerWidget {
  final String label;
  final double amount;
  final IconData icon;
  final VoidCallback onTap;

  const _BalanceMiniStat({
    required this.label,
    required this.amount,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.lightCream.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 14, color: AppColors.darkCharcoal),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    money(amount),
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkCharcoal,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onReports;
  final VoidCallback onBudgets;

  const _QuickActions({
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onReports,
    required this.onBudgets,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: _QuickActionItem(
            icon: Icons.north_east_rounded,
            label: 'Add Expense',
            onTap: onAddExpense,
          ),
        ),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.south_west_rounded,
            label: 'Add Income',
            onTap: onAddIncome,
          ),
        ),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.bar_chart_rounded,
            label: 'Reports',
            onTap: onReports,
          ),
        ),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Budgets',
            onTap: onBudgets,
          ),
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: context.palette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.palette.border),
                boxShadow: [
                  BoxShadow(color: context.palette.shadow, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Icon(icon, color: context.palette.ink),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: context.palette.secondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlySpendingCard extends ConsumerWidget {
  final String monthLabel;
  final double monthTotal;
  final DateTime selectedMonth;
  final List<DateTime> monthOptions;
  final List<double> chartTotals;
  final String Function(DateTime) shortMonth;
  final ValueChanged<DateTime?> onMonthChanged;

  const _MonthlySpendingCard({
    required this.monthLabel,
    required this.monthTotal,
    required this.selectedMonth,
    required this.monthOptions,
    required this.chartTotals,
    required this.shortMonth,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final maxValue = chartTotals.fold<double>(0, (prev, value) => value > prev ? value : prev);
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: context.palette.shadow, blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly Spending',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.palette.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: context.palette.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<DateTime>(
                    value: DateTime(selectedMonth.year, selectedMonth.month),
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: context.palette.secondaryText),
                    items: monthOptions
                        .map(
                          (month) => DropdownMenuItem<DateTime>(
                            value: month,
                            child: Text(
                              shortMonth(month),
                              style: TextStyle(color: context.palette.ink, fontSize: 13),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: onMonthChanged,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                money(monthTotal),
                maxLines: 1,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: context.palette.ink,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Total expenses for $monthLabel',
            style: TextStyle(color: context.palette.secondaryText),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List<Widget>.generate(monthOptions.length, (index) {
                final month = monthOptions[index];
                final value = chartTotals[index];
                final isSelected = month.year == selectedMonth.year && month.month == selectedMonth.month;
                final barHeight = 18 + (value / safeMax) * 90;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TweenAnimationBuilder<double>(
                          key: ValueKey<String>('${month.year}-${month.month}-$value'),
                          tween: Tween<double>(begin: 0, end: barHeight),
                          duration: Duration(milliseconds: 500 + (index * 60)),
                          curve: Curves.easeOutCubic,
                          builder: (context, height, _) {
                            return Container(
                              height: height,
                              decoration: BoxDecoration(
                                color: isSelected ? context.palette.ink : AppColors.dustyRose,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Text(
                          shortMonth(month),
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected ? context.palette.ink : context.palette.secondaryText,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetPreviewCard extends StatelessWidget {
  final VoidCallback onOpenPlan;

  const _BudgetPreviewCard({required this.onOpenPlan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.palette.surfaceAlt,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.palette.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.track_changes_rounded, color: context.palette.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set up a budget',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.palette.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Plan your spending and stay on track.',
                  style: TextStyle(color: context.palette.secondaryText, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onOpenPlan,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.darkCharcoal,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends ConsumerWidget {
  final Expense expense;
  final String dateLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TransactionRow({
    required this.expense,
    required this.dateLabel,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: context.palette.shadow, blurRadius: 14, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          CategoryIcon(category: expense.category, title: expense.title, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: context.palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateLabel,
                  style: TextStyle(fontSize: 12, color: context.palette.secondaryText),
                ),
                const SizedBox(height: 2),
                Text(
                  expense.category,
                  style: TextStyle(fontSize: 12, color: context.palette.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  money(expense.amount, sign: '-'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.palette.ink,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MiniAction(icon: Icons.edit_outlined, onTap: onEdit),
                  const SizedBox(width: 8),
                  _MiniAction(icon: Icons.delete_outline, onTap: onDelete),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, size: 18, color: context.palette.secondaryText),
      ),
    );
  }
}
