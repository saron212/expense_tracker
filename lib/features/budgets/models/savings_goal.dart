class SavingsGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final DateTime createdDate;
  final DateTime? targetDate;

  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    required this.createdDate,
    this.targetDate,
  });

  double get remainingAmount {
    final remaining = targetAmount - savedAmount;
    return remaining < 0 ? 0 : remaining;
  }

  double get progress {
    if (targetAmount <= 0) return 0;
    final value = savedAmount / targetAmount;
    if (value < 0) return 0;
    if (value > 1) return 1;
    return value;
  }

  bool get isCompleted => targetAmount > 0 && savedAmount >= targetAmount;

  SavingsGoal copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? savedAmount,
    DateTime? createdDate,
    DateTime? targetDate,
    bool clearTargetDate = false,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      createdDate: createdDate ?? this.createdDate,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
    );
  }
}
