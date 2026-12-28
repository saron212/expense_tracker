import 'package:expense_tracker/features/settings/models/app_currency.dart';

String formatAmount(double amount, [AppCurrency currency = AppCurrency.usd]) {
  return formatCurrency(amount, currency);
}
