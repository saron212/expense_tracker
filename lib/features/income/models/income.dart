class Income {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;

  const Income({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  Income copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
  }) {
    return Income(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }

  static const List<String> categories = <String>[
    'Salary',
    'Freelance',
    'Business',
    'Gift',
    'Other',
  ];
}
