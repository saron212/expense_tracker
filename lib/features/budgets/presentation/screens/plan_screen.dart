import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/budgets/models/budget.dart';
import 'package:expense_tracker/features/budgets/models/savings_goal.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/budget_providers.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/savings_goal_providers.dart';
import 'package:expense_tracker/features/budgets/presentation/screens/budget_form_screen.dart';
import 'package:expense_tracker/features/budgets/presentation/screens/savings_goal_form_screen.dart';
import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/expenses/presentation/widgets/category_icon.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  String _monthLabel(DateTime month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[month.month - 1]} ${month.year}';
  }

  Future<void> _pickMonth(BuildContext context, WidgetRef ref) async {
    final selected = ref.read(planMonthProvider);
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
                        IconButton(onPressed: () => setDialogState(() => tempYear -= 1), icon: const Icon(Icons.chevron_left)),
                        Expanded(child: Center(child: Text('$tempYear', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.palette.ink)))),
                        IconButton(onPressed: () => setDialogState(() => tempYear += 1), icon: const Icon(Icons.chevron_right)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List<Widget>.generate(12, (index) {
                        final month = index + 1;
                        final isSelected = month == tempMonth;
                        const short = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                        return ChoiceChip(
                          label: Text(short[index]),
                          selected: isSelected,
                          selectedColor: AppColors.blushPink,
                          backgroundColor: context.palette.surfaceAlt,
                          side: BorderSide.none,
                          labelStyle: TextStyle(color: isSelected ? AppColors.darkCharcoal : context.palette.ink, fontWeight: FontWeight.w600),
                          onSelected: (_) => setDialogState(() => tempMonth = month),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(onPressed: () => Navigator.pop(context, DateTime(tempYear, tempMonth)), child: const Text('Apply')),
              ],
            );
          },
        );
      },
    );
    if (picked != null) ref.read(planMonthProvider.notifier).setMonth(picked);
  }

  Future<void> _openBudgetForm(BuildContext context, {Budget? budget, DateTime? month}) async {
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (_) => BudgetFormScreen(budget: budget, initialMonth: month)));
  }

  Future<void> _openGoalForm(BuildContext context, {SavingsGoal? goal}) async {
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (_) => SavingsGoalFormScreen(goal: goal)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(planTabProvider);
    final month = ref.watch(planMonthProvider);
    final budgetsAsync = ref.watch(budgetListProvider);
    final goalsAsync = ref.watch(savingsGoalListProvider);

    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Plan', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: context.palette.ink, height: 1.1)),
                      SizedBox(height: 6),
                      Text('Shape your budgets and savings with calm, clear goals.', style: TextStyle(color: context.palette.secondaryText, fontSize: 13, height: 1.35)),
                    ],
                  ),
                ),
                _RoundIconButton(icon: tab == 'Budgets' ? Icons.add_card_outlined : Icons.flag_outlined, onTap: () => tab == 'Budgets' ? _openBudgetForm(context, month: month) : _openGoalForm(context)),
              ],
            ),
            const SizedBox(height: 18),
            _MonthOverviewCard(
              monthLabel: _monthLabel(month),
              onPickMonth: () => _pickMonth(context, ref),
            ),
            const SizedBox(height: 18),
            _PlanTabs(selected: tab, onChanged: (value) => ref.read(planTabProvider.notifier).setTab(value)),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: tab == 'Budgets'
                  ? _BudgetsSection(
                      key: const ValueKey<String>('budgets'),
                      budgetsAsync: budgetsAsync,
                      onAdd: () => _openBudgetForm(context, month: month),
                      onEdit: (budget) => _openBudgetForm(context, budget: budget, month: month),
                    )
                  : _GoalsSection(
                      key: const ValueKey<String>('goals'),
                      goalsAsync: goalsAsync,
                      onAdd: () => _openGoalForm(context),
                      onEdit: (goal) => _openGoalForm(context, goal: goal),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: context.palette.surface, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 8, offset: Offset(0, 3))]),
        child: Icon(icon, color: context.palette.ink),
      ),
    );
  }
}

class _MonthOverviewCard extends ConsumerWidget {
  const _MonthOverviewCard({required this.monthLabel, required this.onPickMonth});
  final String monthLabel;
  final VoidCallback onPickMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalBudgeted = ref.watch(totalBudgetedForMonthProvider);
    final totalSpent = ref.watch(totalSpentForBudgetedCategoriesProvider);
    final money = ref.watch(moneyFormatterProvider);
    final remaining = (totalBudgeted - totalSpent);
    final progress = totalBudgeted <= 0 ? 0.0 : (totalSpent / totalBudgeted).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x33EBC7C5), blurRadius: 20, offset: Offset(0, 10))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('Monthly Overview', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.darkCharcoal))),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onPickMonth,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: AppColors.lightCream.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 104),
                  child: Text(monthLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkCharcoal)),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.darkCharcoal),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Text(totalBudgeted > 0 ? 'Planned for this month' : 'No budgets planned yet', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(money(totalBudgeted), maxLines: 1, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: AppColors.darkCharcoal)),
          ),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(value: value, minHeight: 8, backgroundColor: Colors.white.withValues(alpha: 0.55), valueColor: const AlwaysStoppedAnimation<Color>(AppColors.darkCharcoal)),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _OverviewStat(label: 'Spent', value: money(totalSpent))),
          Expanded(child: _OverviewStat(label: remaining >= 0 ? 'Remaining' : 'Over by', value: money(remaining.abs()), alignEnd: true)),
        ]),
      ]),
    );
  }
}

class _OverviewStat extends StatelessWidget {
  const _OverviewStat({required this.label, required this.value, this.alignEnd = false});
  final String label;
  final String value;
  final bool alignEnd;
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
      const SizedBox(height: 4),
      SizedBox(
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(value, maxLines: 1, style: const TextStyle(color: AppColors.darkCharcoal, fontSize: 15, fontWeight: FontWeight.w700)),
        ),
      ),
    ]);
  }
}

class _PlanTabs extends StatelessWidget {
  const _PlanTabs({required this.selected, required this.onChanged});
  final String selected;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: context.palette.surfaceAlt, borderRadius: BorderRadius.circular(18)),
      child: Row(children: ['Budgets', 'Goals'].map((tab) {
        final isSelected = tab == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(tab),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(color: isSelected ? context.palette.surface : Colors.transparent, borderRadius: BorderRadius.circular(14), boxShadow: isSelected ? [BoxShadow(color: context.palette.shadow, blurRadius: 8, offset: Offset(0, 2))] : null),
              child: Text(tab, textAlign: TextAlign.center, style: TextStyle(color: isSelected ? context.palette.ink : context.palette.secondaryText, fontWeight: FontWeight.w700)),
            ),
          ),
        );
      }).toList()),
    );
  }
}
class _BudgetsSection extends ConsumerWidget {
  const _BudgetsSection({super.key, required this.budgetsAsync, required this.onAdd, required this.onEdit});
  final AsyncValue<List<Budget>> budgetsAsync;
  final VoidCallback onAdd;
  final ValueChanged<Budget> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final budgets = ref.watch(budgetsForSelectedMonthProvider);
    final totals = ref.watch(expenseTotalsForPlanMonthProvider);
    final totalBudgeted = ref.watch(totalBudgetedForMonthProvider);
    final totalSpent = ref.watch(totalSpentForBudgetedCategoriesProvider);
    final overCount = budgets.where((b) => (totals[b.category] ?? 0) > b.monthlyLimit).length;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: _MiniSummaryCard(label: 'Budgeted', value: money(totalBudgeted, decimalDigits: 0), tint: context.palette.surface)),
        const SizedBox(width: 10),
        Expanded(child: _MiniSummaryCard(label: 'Spent', value: money(totalSpent, decimalDigits: 0), tint: context.palette.surfaceWarm)),
        const SizedBox(width: 10),
        Expanded(child: _MiniSummaryCard(label: 'Over', value: '$overCount', tint: context.palette.surfaceTint)),
      ]),
      const SizedBox(height: 16),
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
        Text('Category Budgets', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.palette.ink)),
        TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add, size: 18), label: const Text('Add budget'), style: TextButton.styleFrom(visualDensity: VisualDensity.compact, minimumSize: const Size(0, 36))),
      ]),
      const SizedBox(height: 6),
      budgetsAsync.when(
        loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: CircularProgressIndicator())),
        error: (error, _) => _InlineError(message: '$error', onRetry: () => ref.read(budgetListProvider.notifier).refresh()),
        data: (_) {
          if (budgets.isEmpty) {
            return _EmptyPlanCard(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No budgets for this month',
              message: 'Create a category budget to track spending limits and stay on course.',
              buttonLabel: 'Add Budget',
              onPressed: onAdd,
            );
          }
          return Column(
            children: List<Widget>.generate(budgets.length, (index) {
              final budget = budgets[index];
              final spent = totals[budget.category] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AnimatedIn(
                  delay: index * 60,
                  child: _BudgetCard(
                    budget: budget,
                    spent: spent,
                    onEdit: () => onEdit(budget),
                    onDelete: () => ref.read(budgetListProvider.notifier).deleteBudget(budget.id),
                  ),
                ),
              );
            }),
          );
        },
      ),
    ]);
  }
}

class _BudgetCard extends ConsumerWidget {
  const _BudgetCard({required this.budget, required this.spent, required this.onEdit, required this.onDelete});
  final Budget budget;
  final double spent;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final limit = budget.monthlyLimit;
    final ratio = limit <= 0 ? 0.0 : spent / limit;
    final progress = ratio.clamp(0.0, 1.0);
    final remaining = limit - spent;
    final isOver = spent > limit;
    final isWarning = !isOver && ratio >= 0.75;
    final statusLabel = isOver ? 'Over budget' : (isWarning ? 'Near limit' : 'On track');
    final statusColor = isOver ? const Color(0xFFD96C6C) : (isWarning ? const Color(0xFFCC8A5A) : const Color(0xFF7BAE8A));
    final statusBg = isOver ? const Color(0xFFFBEAEA) : (isWarning ? const Color(0xFFFBEFDF) : const Color(0xFFEAF4EE));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: context.palette.surface, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 10, offset: Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CategoryIcon(category: budget.category, title: budget.category, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(budget.category, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.palette.ink)),
              const SizedBox(height: 2),
              Text('Limit ${money(limit)}', style: TextStyle(color: context.palette.secondaryText, fontSize: 12)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(999)),
            child: Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(value: value, minHeight: 9, backgroundColor: context.palette.surfaceAlt, valueColor: AlwaysStoppedAnimation<Color>(statusColor)),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _BudgetMeta(label: 'Spent', value: money(spent))),
          Expanded(child: _BudgetMeta(label: isOver ? 'Over by' : 'Remaining', value: money(remaining.abs()), alignCenter: true)),
          Expanded(child: _BudgetMeta(label: 'Used', value: '${(ratio * 100).toStringAsFixed(0)}%', alignEnd: true)),
        ]),
        const SizedBox(height: 8),
        Wrap(alignment: WrapAlignment.end, spacing: 4, children: [
          TextButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 18), label: const Text('Edit'), style: TextButton.styleFrom(visualDensity: VisualDensity.compact, minimumSize: const Size(0, 36))),
          TextButton.icon(onPressed: onDelete, icon: const Icon(Icons.delete_outline, size: 18), label: const Text('Delete'), style: TextButton.styleFrom(foregroundColor: context.palette.secondaryText, visualDensity: VisualDensity.compact, minimumSize: const Size(0, 36))),
        ]),
      ]),
    );
  }
}

class _BudgetMeta extends StatelessWidget {
  const _BudgetMeta({required this.label, required this.value, this.alignCenter = false, this.alignEnd = false});
  final String label;
  final String value;
  final bool alignCenter;
  final bool alignEnd;
  @override
  Widget build(BuildContext context) {
    final align = alignEnd ? CrossAxisAlignment.end : (alignCenter ? CrossAxisAlignment.center : CrossAxisAlignment.start);
    return Column(crossAxisAlignment: align, children: [
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.palette.secondaryText, fontSize: 11)),
      const SizedBox(height: 3),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignEnd
            ? Alignment.centerRight
            : alignCenter
                ? Alignment.center
                : Alignment.centerLeft,
        child: Text(value, maxLines: 1, style: TextStyle(color: context.palette.ink, fontSize: 13, fontWeight: FontWeight.w700)),
      ),
    ]);
  }
}
class _GoalsSection extends ConsumerWidget {
  const _GoalsSection({super.key, required this.goalsAsync, required this.onAdd, required this.onEdit});
  final AsyncValue<List<SavingsGoal>> goalsAsync;
  final VoidCallback onAdd;
  final ValueChanged<SavingsGoal> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final goals = ref.watch(savingsGoalListProvider).value ?? const <SavingsGoal>[];
    final target = ref.watch(totalSavingsTargetProvider);
    final saved = ref.watch(totalSavingsSavedProvider);
    final completed = goals.where((g) => g.isCompleted).length;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: _MiniSummaryCard(label: 'Saved', value: money(saved, decimalDigits: 0), tint: context.palette.surface)),
        const SizedBox(width: 10),
        Expanded(child: _MiniSummaryCard(label: 'Target', value: money(target, decimalDigits: 0), tint: context.palette.surfaceWarm)),
        const SizedBox(width: 10),
        Expanded(child: _MiniSummaryCard(label: 'Done', value: '$completed', tint: context.palette.surfaceTint)),
      ]),
      const SizedBox(height: 16),
      Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
        Text('Savings Goals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.palette.ink)),
        TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add, size: 18), label: const Text('Add goal'), style: TextButton.styleFrom(visualDensity: VisualDensity.compact, minimumSize: const Size(0, 36))),
      ]),
      const SizedBox(height: 6),
      goalsAsync.when(
        loading: () => const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: CircularProgressIndicator())),
        error: (error, _) => _InlineError(message: '$error', onRetry: () => ref.read(savingsGoalListProvider.notifier).refresh()),
        data: (_) {
          if (goals.isEmpty) {
            return _EmptyPlanCard(
              icon: Icons.savings_outlined,
              title: 'Start your first savings goal',
              message: 'Set a target and watch your progress grow. Contributions stay separate from expenses and income.',
              buttonLabel: 'Create Goal',
              onPressed: onAdd,
            );
          }
          return Column(
            children: List<Widget>.generate(goals.length, (index) {
              final goal = goals[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AnimatedIn(
                  delay: index * 60,
                  child: _GoalCard(
                    goal: goal,
                    onEdit: () => onEdit(goal),
                    onDelete: () => ref.read(savingsGoalListProvider.notifier).deleteGoal(goal.id),
                    onAddMoney: (amount) => ref.read(savingsGoalListProvider.notifier).addMoneyToGoal(goal.id, amount),
                    onUpdateSaved: (amount) => ref.read(savingsGoalListProvider.notifier).updateGoal(goal.copyWith(savedAmount: amount)),
                  ),
                ),
              );
            }),
          );
        },
      ),
    ]);
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard({
    required this.goal,
    required this.onEdit,
    required this.onDelete,
    required this.onAddMoney,
    required this.onUpdateSaved,
  });

  final SavingsGoal goal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<double> onAddMoney;
  final ValueChanged<double> onUpdateSaved;

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _showMoneyDialog(BuildContext context, WidgetRef ref, bool isAdd) async {
    final currencySymbol = ref.read(currencyProvider).symbolWithSpace;
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: context.palette.surface,
          title: Text(isAdd ? 'Add money to ${goal.name}' : 'Update saved amount'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isAdd ? 'Amount to add' : 'New saved total',
                prefixText: currencySymbol,
              ),
              validator: (value) {
                final parsed = double.tryParse((value ?? '').trim());
                if (parsed == null || parsed < 0 || (isAdd && parsed <= 0)) return 'Enter a valid amount';
                if (!isAdd && parsed > goal.targetAmount) return 'Cannot exceed target amount';
                return null;
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final value = double.parse(controller.text.trim());
                  Navigator.pop(context);
                  if (isAdd) {
                    onAddMoney(value);
                  } else {
                    onUpdateSaved(value);
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(moneyFormatterProvider);
    final progress = goal.progress;
    final completed = goal.isCompleted;
    final statusColor = completed ? const Color(0xFF6AA882) : AppColors.dustyRose;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: completed
            ? (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF3D2833)
                : const Color(0xFFF8E4EC))
            : context.palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: completed ? Border.all(color: AppColors.blushPink, width: 1.4) : null,
        boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 68,
            height: 68,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 750),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => SizedBox(
                    width: 68,
                    height: 68,
                    child: CircularProgressIndicator(value: value, strokeWidth: 7, backgroundColor: context.palette.surfaceAlt, valueColor: AlwaysStoppedAnimation<Color>(statusColor)),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 750),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => Text('${(value * 100).toStringAsFixed(0)}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.palette.ink)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(goal.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.palette.ink)),
              const SizedBox(height: 4),
              Text('Saved ${money(goal.savedAmount)} of ${money(goal.targetAmount)}', style: TextStyle(color: context.palette.secondaryText, fontSize: 12)),
              const SizedBox(height: 4),
              Text(goal.targetDate == null ? 'No target date' : 'Target: ${_formatDate(goal.targetDate!)}', style: TextStyle(color: context.palette.secondaryText, fontSize: 11)),
            ]),
          ),
        ]),
        if (completed)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.softPink, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const Icon(Icons.celebration_rounded, color: AppColors.darkCharcoal, size: 20),
              const SizedBox(width: 8),
              const Expanded(child: Text('Goal reached! Amazing job celebrating your progress.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkCharcoal))),
            ]),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('Remaining: ${money(goal.remainingAmount)}', style: TextStyle(color: context.palette.ink, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 4,
          runSpacing: 4,
          children: [
            TextButton.icon(
              onPressed: completed ? null : () => _showMoneyDialog(context, ref, true),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add money'),
            ),
            IconButton(onPressed: () => _showMoneyDialog(context, ref, false), tooltip: 'Update saved amount', icon: const Icon(Icons.tune_rounded, size: 20)),
            IconButton(onPressed: onEdit, tooltip: 'Edit goal', icon: const Icon(Icons.edit_outlined, size: 20)),
            IconButton(onPressed: onDelete, tooltip: 'Delete goal', icon: const Icon(Icons.delete_outline, size: 20), color: context.palette.secondaryText),
          ],
        ),
      ]),
    );
  }
}
class _MiniSummaryCard extends StatelessWidget {
  const _MiniSummaryCard({required this.label, required this.value, required this.tint});
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(18), border: Border.all(color: context.palette.surfaceAlt)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: context.palette.secondaryText, fontSize: 11, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: TextStyle(color: context.palette.ink, fontSize: 17, fontWeight: FontWeight.w700))),
      ]),
    );
  }
}

class _EmptyPlanCard extends StatelessWidget {
  const _EmptyPlanCard({required this.icon, required this.title, required this.message, required this.buttonLabel, required this.onPressed});
  final IconData icon;
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: context.palette.surface, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 10, offset: Offset(0, 4))]),
      child: Column(children: [
        Container(width: 64, height: 64, decoration: BoxDecoration(color: context.palette.surfaceAlt, shape: BoxShape.circle), child: Icon(icon, color: AppColors.dustyRose, size: 30)),
        const SizedBox(height: 14),
        Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: context.palette.ink)),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center, style: TextStyle(color: context.palette.secondaryText, fontSize: 13, height: 1.4)),
        const SizedBox(height: 16),
        ElevatedButton.icon(onPressed: onPressed, icon: const Icon(Icons.add), label: Text(buttonLabel)),
      ]),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: context.palette.surface, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        Text('Could not load data: $message', textAlign: TextAlign.center),
        const SizedBox(height: 10),
        ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
      ]),
    );
  }
}

class _AnimatedIn extends StatefulWidget {
  const _AnimatedIn({required this.child, this.delay = 0});
  final Widget child;
  final int delay;

  @override
  State<_AnimatedIn> createState() => _AnimatedInState();
}

class _AnimatedInState extends State<_AnimatedIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _offset = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    if (widget.delay > 0) {
      Future<void>.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _controller.forward();
      });
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: SlideTransition(position: _offset, child: widget.child));
  }
}
