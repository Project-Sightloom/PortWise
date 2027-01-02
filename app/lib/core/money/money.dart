/// ISO 4217 codes the app offers, with their number of decimal places. Checked
/// against the list published on 17 September 2026.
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
  'AUD': 2,
  'CAD': 2,
  'HKD': 2,
  'NZD': 2,
  'CNY': 2,
  'MYR': 2,
  'THB': 2,
  'IDR': 2,
  'PHP': 2,
  'VND': 0,
  'BDT': 2,
  'PKR': 2,
  'MVR': 2,
  'MUR': 2,
  'QAR': 2,
  'SAR': 2,
  'EGP': 2,
  'TRY': 2,
  'KES': 2,
  'TZS': 2,
  'ZAR': 2,
  'NGN': 2,
  'BRL': 2,
  'ARS': 2,
  'PAB': 2,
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
