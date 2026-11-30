import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static String num(double v, [int decimals = 1]) {
    if (v.isNaN || v.isInfinite) return '--';
    return v.toStringAsFixed(decimals);
  }

  static String deg(double v, [int decimals = 1]) => '${num(v, decimals)}°';

  static String dateTime(DateTime d) =>
      DateFormat('d MMM yyyy, HH:mm').format(d);

  /// Trims trailing zeros for the unit converter.
  static String smart(double v) {
    if (v.isNaN || v.isInfinite) return '--';
    final abs = v.abs();
    if (abs != 0 && (abs >= 1e9 || abs < 1e-6)) {
      return v.toStringAsExponential(4);
    }
    var s = v.toStringAsFixed(6);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
    return s;
  }
}
