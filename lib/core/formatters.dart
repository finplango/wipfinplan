import 'constants.dart';

String formatMoney(double value) => '$currencySymbol${value.toStringAsFixed(2)}';

String formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
