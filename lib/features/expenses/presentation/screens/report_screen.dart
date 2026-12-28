import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/expenses/presentation/providers/expense_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/providers/report_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/category_icon.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/report_donut_chart.dart';
import 'package:expense_tracker/features/income/presentation/providers/income_providers.dart';
import 'package:expense_tracker/features/income/presentation/screens/income_form_screen.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';

class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  static const List<Color> _expensePalette = <Color>[
    AppColors.dustyRose,
    AppColors.blushPink,
    Color(0xFFD8B4A0),
    AppColors.darkCharcoal,
    Color(0xFFE7C9B8),
    Color(0xFFCFA8A6),
  ];

  static const List<Color> _incomePalette = <Color>[
    AppColors.dustyRose,
    AppColors.blushPink,
    Color(0xFFD8B4A0),
    AppColors.darkCharcoal,
  ];

  String _monthYearLabel(DateTime month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[month.month - 1]} ${month.year}';
  }

  Future<void> _pickMonthYear(BuildContext context, WidgetRef ref) async {
    final selected = ref.read(reportMonthProvider);
    final now = DateTime.now();
    int tempYear = selected.year;
    int tempMonth = selected.month;
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: context.palette.surface,
              title: const Text('Select month'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => setDialogState(() => tempYear -= 1),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              '$tempYear',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: context.palette.ink,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            if (tempYear < now.year + 1) {
                              setDialogState(() => tempYear += 1);
                            }
                          },
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List<Widget>.generate(12, (index) {
                        final month = index + 1;
                        final isSelected = month == tempMonth;
                        const short = [
                          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                        ];
                        return ChoiceChip(
                          label: Text(short[index]),
                          selected: isSelected,
                          selectedColor: AppColors.blushPink,
                          backgroundColor: context.palette.surfaceAlt,
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.darkCharcoal : context.palette.ink,
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide.none,
                          onSelected: (_) => setDialogState(() => tempMonth = month),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, DateTime(tempYear, tempMonth)),
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
    if (picked != null) {
      ref.read(reportMonthProvider.notifier).setMonth(picked);
    }
  }

  Future<void> _openAddIncome(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const IncomeFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(reportMonthProvider);
    final period = ref.watch(reportPeriodProvider);
    final tab = ref.watch(reportTabProvider);
    final expensesAsync = ref.watch(expenseListProvider);
    final incomesAsync = ref.watch(incomeListProvider);

    final isLoading = tab == 'Expenses'
        ? expensesAsync.isLoading && !expensesAsync.hasValue
        : incomesAsync.isLoading && !incomesAsync.hasValue;
    final hasError = tab == 'Expenses' ? expensesAsync.hasError : incomesAsync.hasError;
    final error = tab == 'Expenses' ? expensesAsync.error : incomesAsync.error;

    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLoading
              ? const Center(key: ValueKey<String>('report-loading'), child: CircularProgressIndicator())
              : hasError
                  ? _ErrorState(
                      key: const ValueKey<String>('report-error'),
                      message: '$error',
                      onRetry: () {
                        ref.read(expenseListProvider.notifier).refresh();
                        ref.read(incomeListProvider.notifier).refresh();
                      },
                    )
                  : ListView(
                      key: ValueKey<String>('report-$tab-$period-${selectedMonth.month}-${selectedMonth.year}'),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                      children: [
                        _Header(
                          monthLabel: switch (period) {
                            ReportPeriod.week => 'This week',
                            ReportPeriod.month => _monthYearLabel(selectedMonth),
                            ReportPeriod.year => '${selectedMonth.year}',
                          },
                          onPickMonth: () => _pickMonthYear(context, ref),
                        ),
                        const SizedBox(height: 18),
                        _Tabs(
                          selected: tab,
                          onChanged: (value) => ref.read(reportTabProvider.notifier).setTab(value),
                        ),
                        const SizedBox(height: 16),
                        _PeriodFilter(
                          selected: period,
                          onChanged: (value) => ref.read(reportPeriodProvider.notifier).setPeriod(value),
                        ),
                        const SizedBox(height: 20),
                        if (tab == 'Expenses')
                          _ExpenseReport(
                            palette: _expensePalette,
                            period: period,
                          )
                        else
                          _IncomeReport(
                            palette: _incomePalette,
                            onAddIncome: () => _openAddIncome(context),
                          ),
                      ],
                    ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.monthLabel, required this.onPickMonth});

  final String monthLabel;
  final VoidCallback onPickMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reports',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: context.palette.ink,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: onPickMonth,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        monthLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.palette.secondaryText, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: context.palette.secondaryText),
                  ],
                ),
              ),
            ],
          ),
        ),
        _CircleIcon(icon: Icons.calendar_month_outlined, onTap: onPickMonth),
      ],
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: context.palette.shadow, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Icon(icon, size: 19, color: context.palette.ink),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onChanged});
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.palette.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: ['Expenses', 'Income'].map((tab) {
          final isSelected = tab == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? context.palette.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: isSelected
                      ? [BoxShadow(color: context.palette.shadow, blurRadius: 8, offset: Offset(0, 2))]
                      : null,
                ),
                child: Text(
                  tab,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? context.palette.ink : context.palette.secondaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PeriodFilter extends StatelessWidget {
  const _PeriodFilter({required this.selected, required this.onChanged});
  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = {
      ReportPeriod.week: 'This Week',
      ReportPeriod.month: 'This Month',
      ReportPeriod.year: 'This Year',
    };
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: ReportPeriod.values.map((period) {
        final isSelected = period == selected;
        return GestureDetector(
          onTap: () => onChanged(period),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.darkCharcoal : context.palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isSelected ? AppColors.darkCharcoal : context.palette.surfaceAlt),
            ),
            child: Text(
              labels[period]!,
              style: TextStyle(
                color: isSelected ? Colors.white : context.palette.secondaryText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
class _ExpenseReport extends ConsumerWidget {
  const _ExpenseReport({required this.palette, required this.period});
  final List<Color> palette;
  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(filteredReportExpensesProvider);
    final money = ref.watch(moneyFormatterProvider);
    final total = ref.watch(reportExpenseTotalProvider);
    final categoryTotals = ref.watch(reportExpenseCategoryTotalsProvider);
    final average = ref.watch(reportAverageExpenseProvider);
    final highest = ref.watch(reportHighestExpenseCategoryProvider);

    final segments = <DonutSegment>[];
    int i = 0;
    for (final entry in categoryTotals.entries) {
      segments.add(DonutSegment(
        label: entry.key,
        value: entry.value,
        color: palette[i % palette.length],
      ));
      i++;
    }

    final periodLabel = switch (period) {
      ReportPeriod.week => 'this week',
      ReportPeriod.month => 'this month',
      ReportPeriod.year => 'this year',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 16, offset: Offset(0, 8))],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Spending Overview',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: context.palette.ink),
                    ),
                  ),
                  Text(
                    periodLabel,
                    style: TextStyle(color: context.palette.secondaryText, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ReportDonutChart(
                segments: segments,
                total: total,
                centerLabel: 'Total Expenses',
                centerValue: money(total),
              ),
              const SizedBox(height: 10),
              Text(
                expenses.isEmpty ? 'No expenses in this period.' : '${expenses.length} transactions in $periodLabel',
                style: TextStyle(color: context.palette.secondaryText, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Category Breakdown',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.palette.ink),
        ),
        const SizedBox(height: 12),
        if (categoryTotals.isEmpty)
          const _EmptyBreakdown(message: 'No expense categories to show for this period.')
        else
          ...List<Widget>.generate(categoryTotals.length, (index) {
            final entry = categoryTotals.entries.elementAt(index);
            final percent = total <= 0 ? 0.0 : (entry.value / total);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CategoryBreakdownRow(
                category: entry.key,
                amount: entry.value,
                percent: percent,
                color: palette[index % palette.length],
              ),
            );
          }),
        const SizedBox(height: 10),
        _SummaryGrid(
          cards: [
            _SummaryCardData('Total Spending', money(total), Icons.payments_outlined, context.palette.surfaceAlt),
            _SummaryCardData('Average Spending', money(average), Icons.show_chart_rounded, context.palette.surfaceWarm),
            _SummaryCardData('Highest Category', highest, Icons.workspace_premium_outlined, context.palette.surfaceTint),
            _SummaryCardData('Transactions', '${expenses.length}', Icons.receipt_long_outlined, context.palette.surface),
          ],
        ),
      ],
    );
  }
}
class _IncomeReport extends ConsumerWidget {
  const _IncomeReport({required this.palette, required this.onAddIncome});
  final List<Color> palette;
  final VoidCallback onAddIncome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incomes = ref.watch(filteredReportIncomesProvider);
    final money = ref.watch(moneyFormatterProvider);
    final total = ref.watch(reportIncomeTotalProvider);
    final categoryTotals = ref.watch(reportIncomeCategoryTotalsProvider);
    final average = incomes.isEmpty ? 0.0 : total / incomes.length;
    final highest = categoryTotals.isEmpty ? 'None' : categoryTotals.keys.first;

    final segments = <DonutSegment>[];
    int i = 0;
    for (final entry in categoryTotals.entries) {
      segments.add(DonutSegment(
        label: entry.key,
        value: entry.value,
        color: palette[i % palette.length],
      ));
      i++;
    }

    if (incomes.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 16, offset: Offset(0, 8))],
        ),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: context.palette.surfaceAlt, shape: BoxShape.circle),
              child: const Icon(Icons.savings_outlined, color: AppColors.dustyRose, size: 34),
            ),
            const SizedBox(height: 16),
            Text(
              'No income in this period',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.palette.ink),
            ),
            const SizedBox(height: 8),
            Text(
              'Add income to see totals, distribution, and category insights here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.palette.secondaryText, height: 1.4),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onAddIncome,
              icon: const Icon(Icons.add),
              label: const Text('Add Income'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 16, offset: Offset(0, 8))],
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Income Overview',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: context.palette.ink),
                ),
              ),
              const SizedBox(height: 18),
              ReportDonutChart(
                segments: segments,
                total: total,
                centerLabel: 'Total Income',
                centerValue: money(total),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Income Breakdown',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.palette.ink),
        ),
        const SizedBox(height: 12),
        ...List<Widget>.generate(categoryTotals.length, (index) {
          final entry = categoryTotals.entries.elementAt(index);
          final percent = total <= 0 ? 0.0 : (entry.value / total);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CategoryBreakdownRow(
              category: entry.key,
              amount: entry.value,
              percent: percent,
              color: palette[index % palette.length],
              isIncome: true,
            ),
          );
        }),
        const SizedBox(height: 10),
        _SummaryGrid(
          cards: [
            _SummaryCardData('Total Income', money(total), Icons.savings_outlined, context.palette.surfaceAlt),
            _SummaryCardData('Average Income', money(average), Icons.show_chart_rounded, context.palette.surfaceWarm),
            _SummaryCardData('Top Source', highest, Icons.workspace_premium_outlined, context.palette.surfaceTint),
            _SummaryCardData('Entries', '${incomes.length}', Icons.receipt_long_outlined, context.palette.surface),
          ],
        ),
      ],
    );
  }
}
class _CategoryBreakdownRow extends ConsumerWidget {
  const _CategoryBreakdownRow({
    required this.category,
    required this.amount,
    required this.percent,
    required this.color,
    this.isIncome = false,
  });

  final String category;
  final double amount;
  final double percent;
  final Color color;
  final bool isIncome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Row(
        children: [
          isIncome
              ? Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: context.palette.surfaceAlt, borderRadius: BorderRadius.circular(14)),
                  child: Icon(Icons.south_west_rounded, color: context.palette.ink, size: 20),
                )
              : CategoryIcon(category: category, title: category, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w600, color: context.palette.ink),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        money(amount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: TextStyle(fontWeight: FontWeight.w700, color: context.palette.ink),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: percent),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return LinearProgressIndicator(
                              value: value,
                              minHeight: 7,
                              backgroundColor: context.palette.surfaceAlt,
                              valueColor: AlwaysStoppedAnimation<Color>(color),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 42,
                      child: Text(
                        '${(percent * 100).toStringAsFixed(0)}%',
                        textAlign: TextAlign.right,
                        style: TextStyle(color: context.palette.secondaryText, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCardData {
  const _SummaryCardData(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.cards});
  final List<_SummaryCardData> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth > 420 ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards.map((card) {
            return SizedBox(
              width: width,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: card.color,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.palette.surfaceAlt),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(card.icon, color: context.palette.ink, size: 20),
                    const SizedBox(height: 14),
                    Text(
                      card.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.palette.secondaryText, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      card.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.palette.ink, fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _EmptyBreakdown extends StatelessWidget {
  const _EmptyBreakdown({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(message, style: TextStyle(color: context.palette.secondaryText)),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
