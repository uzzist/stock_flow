abstract final class Money {
  static final RegExp _pattern = RegExp(r'^(\d{1,9})(?:\.(\d{1,2}))?$');

  static final RegExp _thousands = RegExp(r'\B(?=(\d{3})+\.)');

  static String format(int minorUnits) =>
      '\$${toInput(minorUnits).replaceAll(_thousands, ',')}';

  static String toInput(int minorUnits) {
    final cents = (minorUnits % 100).toString().padLeft(2, '0');
    return '${minorUnits ~/ 100}.$cents';
  }

  static int? tryParse(String input) {
    final match = _pattern.firstMatch(input.trim());
    if (match == null) return null;
    final cents = (match[2] ?? '').padRight(2, '0');
    return int.parse(match[1]!) * 100 + int.parse(cents);
  }
}
