import 'package:intl/intl.dart';

final _rupiahFull = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

String formatRupiah(num value) => _rupiahFull.format(value);

/// Format ringkas seperti "Rp 28.9jt" / "Rp 850rb".
String formatRupiahSingkat(num value) {
  if (value >= 1000000000) {
    return 'Rp ${(value / 1000000000).toStringAsFixed(1)}M';
  } else if (value >= 1000000) {
    return 'Rp ${(value / 1000000).toStringAsFixed(1)}jt';
  } else if (value >= 1000) {
    return 'Rp ${(value / 1000).toStringAsFixed(0)}rb';
  }
  return formatRupiah(value);
}
