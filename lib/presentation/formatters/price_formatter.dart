import 'package:intl/intl.dart';

class PriceFormatter {
  static final NumberFormat _currency =
      NumberFormat.simpleCurrency(locale: 'pt_BR');

  static String format(double value) => _currency.format(value);
}
