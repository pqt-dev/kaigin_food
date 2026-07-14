/// Formats a VND amount for display, e.g. `45000` → `45.000₫`.
///
/// Vietnamese đồng has no minor unit, so amounts are rounded to whole đồng and
/// grouped in thousands with a dot separator.
extension MoneyX on num {
  String get asVnd {
    final value = round();
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    final sign = value < 0 ? '-' : '';
    return '$sign$buffer₫';
  }
}
