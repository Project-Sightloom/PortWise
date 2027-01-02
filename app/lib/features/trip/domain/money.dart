/// ISO 4217 codes offered for expenses, with their number of decimal places.
const currencyDecimals = <String, int>{
  'INR': 2,
  'USD': 2,
  'EUR': 2,
  'GBP': 2,
  'AED': 2,
  'SGD': 2,
  'LKR': 2,
  'JPY': 0,
  'KRW': 0,
  'KWD': 3,
  'BHD': 3,
  'OMR': 3,
};

/// Keeps every total well inside what the web build can count exactly.
const maxAmountMinor = 100000000000;

int _decimals(String currency) =>
    currencyDecimals[currency] ??
    (throw ArgumentError.value(currency, 'currency', 'Unsupported currency'));

/// Whole minor units for what the user typed, or null if it is not a valid
/// amount in [currency]. A comma is read as a thousands separator.
int? parseAmount(String text, String currency) {
  final decimals = _decimals(currency);
  final match = RegExp(r'^(\d{1,12})(?:\.(\d*))?$')
      .firstMatch(text.trim().replaceAll(',', ''));
  if (match == null) return null;
  final fraction = match[2] ?? '';
  if (fraction.length > decimals) return null;
  var value = int.parse(match[1]!);
  for (var i = 0; i < decimals; i++) {
    value *= 10;
  }
  if (decimals > 0) value += int.parse(fraction.padRight(decimals, '0'));
  return value > maxAmountMinor ? null : value;
}

/// For example "INR 1250.50" or "-USD 3.00".
String formatAmount(int minor, String currency) {
  final decimals = _decimals(currency);
  final sign = minor < 0 ? '-' : '';
  final digits = '${minor.abs()}'.padLeft(decimals + 1, '0');
  final split = digits.length - decimals;
  final number = decimals == 0
      ? digits
      : '${digits.substring(0, split)}.${digits.substring(split)}';
  return '$sign$currency $number';
}
