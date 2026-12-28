import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/budgets/models/budget.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/budget_providers.dart';
import 'package:expense_tracker/features/expenses/models/expense.dart';
import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';

class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({super.key, this.budget, this.initialMonth});

  final Budget? budget;
  final DateTime? initialMonth;

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();
  late String _category;
  late DateTime _selectedMonth;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final source = widget.budget;
    final now = DateTime.now();
    _category = source?.category ?? Expense.categories.first;
    _selectedMonth = DateTime(
      (source?.month ?? widget.initialMonth ?? now).year,
      (source?.month ?? widget.initialMonth ?? now).month,
    );
    _limitController.text = source?.monthlyLimit.toStringAsFixed(2) ?? '';
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  String _monthLabel(DateTime month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[month.month - 1]} ${month.year}';
  }

  Future<void> _pickMonth() async {
    int tempYear = _selectedMonth.year;
    int tempMonth = _selectedMonth.month;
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
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.palette.ink),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setDialogState(() => tempYear += 1),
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
                        final selected = month == tempMonth;
                        const short = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                        return ChoiceChip(
                          label: Text(short[index]),
                          selected: selected,
                          selectedColor: AppColors.blushPink,
                          backgroundColor: context.palette.surfaceAlt,
                          side: BorderSide.none,
                          labelStyle: TextStyle(color: selected ? AppColors.darkCharcoal : context.palette.ink, fontWeight: FontWeight.w600),
                          onSelected: (_) => setDialogState(() => tempMonth = month),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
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
      setState(() => _selectedMonth = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final limit = double.parse(_limitController.text.trim());
    final notifier = ref.read(budgetListProvider.notifier);
    final budget = Budget(
      id: widget.budget?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      category: _category,
      monthlyLimit: limit,
      month: DateTime(_selectedMonth.year, _selectedMonth.month),
      createdDate: widget.budget?.createdDate ?? DateTime.now(),
    );
    final error = widget.budget == null
        ? await notifier.addBudget(budget)
        : await notifier.updateBudget(budget);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.budget != null;
    final currencySymbol = ref.watch(currencyProvider).symbolWithSpace;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Budget' : 'Add Budget'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.palette.surface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: context.palette.shadow, blurRadius: 14, offset: Offset(0, 6))],
                  ),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        key: ValueKey<String>(_category),
                        initialValue: _category,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_outlined)),
                        items: Expense.categories
                            .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _category = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _limitController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: 'Monthly limit', prefixIcon: const Icon(Icons.payments_outlined), prefixText: currencySymbol),
                        validator: (value) {
                          final parsed = double.tryParse((value ?? '').trim());
                          if (parsed == null) return 'Enter a valid amount';
                          if (parsed <= 0) return 'Limit must be greater than zero';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _pickMonth,
                        borderRadius: BorderRadius.circular(16),
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Month', prefixIcon: Icon(Icons.calendar_month_outlined)),
                          child: Row(
                            children: [
                              Expanded(child: Text(_monthLabel(_selectedMonth))),
                              Icon(Icons.keyboard_arrow_down_rounded, color: context.palette.secondaryText),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  child: Text(_saving ? 'Saving...' : (isEditing ? 'Save Changes' : 'Create Budget')),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
