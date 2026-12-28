import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:expense_tracker/features/budgets/models/savings_goal.dart';
import 'package:expense_tracker/features/budgets/presentation/providers/savings_goal_providers.dart';
import 'package:expense_tracker/features/expenses/presentation/theme/app_colors.dart';
import 'package:expense_tracker/features/settings/providers/settings_providers.dart';

class SavingsGoalFormScreen extends ConsumerStatefulWidget {
  const SavingsGoalFormScreen({super.key, this.goal});

  final SavingsGoal? goal;

  @override
  ConsumerState<SavingsGoalFormScreen> createState() => _SavingsGoalFormScreenState();
}

class _SavingsGoalFormScreenState extends ConsumerState<SavingsGoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _savedController = TextEditingController();
  DateTime? _targetDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final goal = widget.goal;
    _nameController.text = goal?.name ?? '';
    _targetController.text = goal?.targetAmount.toStringAsFixed(2) ?? '';
    _savedController.text = goal?.savedAmount.toStringAsFixed(2) ?? '0.00';
    _targetDate = goal?.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now.add(const Duration(days: 30)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.dustyRose,
                  onPrimary: Colors.white,
                  surface: context.palette.surface,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final goal = SavingsGoal(
      id: widget.goal?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      targetAmount: double.parse(_targetController.text.trim()),
      savedAmount: double.parse(_savedController.text.trim()),
      createdDate: widget.goal?.createdDate ?? DateTime.now(),
      targetDate: _targetDate,
    );
    final notifier = ref.read(savingsGoalListProvider.notifier);
    if (widget.goal == null) {
      await notifier.addGoal(goal);
    } else {
      await notifier.updateGoal(goal);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.goal != null;
    final currencySymbol = ref.watch(currencyProvider).symbolWithSpace;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Savings Goal' : 'Add Savings Goal'),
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
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Goal name', hintText: 'e.g. Emergency Fund', prefixIcon: Icon(Icons.flag_outlined)),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) return 'Goal name is required';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _targetController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: 'Target amount', prefixIcon: const Icon(Icons.track_changes_outlined), prefixText: currencySymbol),
                        validator: (value) {
                          final parsed = double.tryParse((value ?? '').trim());
                          if (parsed == null) return 'Enter a valid amount';
                          if (parsed <= 0) return 'Target must be greater than zero';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _savedController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: 'Saved amount', prefixIcon: const Icon(Icons.savings_outlined), prefixText: currencySymbol),
                        validator: (value) {
                          final parsed = double.tryParse((value ?? '').trim());
                          if (parsed == null) return 'Enter a valid amount';
                          if (parsed < 0) return 'Saved amount cannot be negative';
                          final target = double.tryParse(_targetController.text.trim());
                          if (target != null && parsed > target) return 'Saved amount cannot exceed target';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(16),
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Target date (optional)', prefixIcon: Icon(Icons.event_outlined)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _targetDate == null ? 'No target date' : _formatDate(_targetDate!),
                                  style: TextStyle(color: _targetDate == null ? context.palette.secondaryText : context.palette.ink),
                                ),
                              ),
                              if (_targetDate != null)
                                GestureDetector(
                                  onTap: () => setState(() => _targetDate = null),
                                  child: Icon(Icons.close, size: 18, color: context.palette.secondaryText),
                                )
                              else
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
                  child: Text(_saving ? 'Saving...' : (isEditing ? 'Save Changes' : 'Create Goal')),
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
