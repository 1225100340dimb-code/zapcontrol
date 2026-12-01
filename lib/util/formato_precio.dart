import 'package:intl/intl.dart';

String formatearPrecio(num precio) {
  final formato = NumberFormat.currency(
    locale: 'es_MX',
    symbol: '\$',
    decimalDigits: 2,
  );

  return formato.format(precio);
}
