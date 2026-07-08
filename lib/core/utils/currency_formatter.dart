import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(dynamic price) {
    if (price == null) return 'Rp 0';
    final numPrice = price is num ? price : num.tryParse(price.toString()) ?? 0;
    return _formatter.format(numPrice);
  }
}
