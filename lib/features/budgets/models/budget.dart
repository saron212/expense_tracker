class Budget {
  final String id;
  final String category;
  final double monthlyLimit;
  final DateTime month;
  final DateTime createdDate;

  const Budget({
    required this.id,
    required this.category,
    required this.monthlyLimit,
    required this.month,
    required this.createdDate,
  });

  DateTime get normalizedMonth => DateTime(month.year, month.month);

  Budget copyWith({
    String? id,
    String? category,
    double? monthlyLimit,
    DateTime? month,
    DateTime? createdDate,
  }) {
    return Budget(
      id: id ?? this.id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      month: month ?? this.month,
      createdDate: createdDate ?? this.createdDate,
    );
  }
}
