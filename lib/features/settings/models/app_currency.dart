class AppCurrency {
  final String code;
  final String name;
  final String symbol;

  const AppCurrency({
    required this.code,
    required this.name,
    required this.symbol,
  });

  static const AppCurrency usd = AppCurrency(
    code: 'USD',
    name: 'US Dollar',
    symbol: r'$',
  );

  static const AppCurrency etb = AppCurrency(
    code: 'ETB',
    name: 'Ethiopian Birr',
    symbol: 'Br',
  );

  static const AppCurrency eur = AppCurrency(
    code: 'EUR',
    name: 'Euro',
    symbol: '\u20AC',
  );

  static const AppCurrency gbp = AppCurrency(
    code: 'GBP',
    name: 'British Pound',
    symbol: '\u00A3',
  );

  static const List<AppCurrency> supported = <AppCurrency>[
    usd,
    etb,
    eur,
    gbp,
  ];

  String get symbolWithSpace => symbol == 'Br' ? 'Br ' : symbol;

  String get label => '$code — $name ($symbol)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is AppCurrency && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

String _groupInteger(String digits) {
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }
  return buffer.toString();
}

String formatCurrency(
  double amount,
  AppCurrency currency, {
  String sign = '',
  int decimalDigits = 2,
}) {
  final fixed = amount.abs().toStringAsFixed(decimalDigits);
  final parts = fixed.split('.');
  final whole = _groupInteger(parts[0]);
  final decimals = parts.length > 1 ? '.${parts[1]}' : '';
  final effectiveSign = sign.isNotEmpty ? sign : (amount < 0 ? '-' : '');
  final space = currency.symbol == 'Br' ? ' ' : '';
  return '$effectiveSign${currency.symbol}$space$whole$decimals';
}

class MoneyFormatter {
  const MoneyFormatter(this.currency);

  final AppCurrency currency;

  String call(double amount, {String sign = '', int decimalDigits = 2}) {
    return formatCurrency(
      amount,
      currency,
      sign: sign,
      decimalDigits: decimalDigits,
    );
  }

  String get symbolWithSpace => currency.symbolWithSpace;
}
