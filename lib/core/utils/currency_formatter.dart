import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _format = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  static String format(double value) => _format.format(value);

  static String formatCompact(double value) =>
      'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
}
