import '../../../core/money/money.dart';

/// Indicative rates against the US dollar. Each rate is the decimal text the
/// source sent, so nothing is lost before the one rounding at the end.
class RateTable {
  RateTable({required Map<String, String> perDollar, required this.oldest})
    : perDollar = {
        for (final MapEntry(:key, :value) in perDollar.entries)
          if (currencyDecimals.containsKey(key) && _parse(value) != null)
            key: value,
        'USD': '1',
      };

  factory RateTable.fromJson(Map<String, Object?> json) => RateTable(
    perDollar: (json['perDollar']! as Map).cast(),
    oldest: DateTime.parse(json['oldest']! as String),
  );

  /// How much of each currency one US dollar buys.
  final Map<String, String> perDollar;

  /// The date of the oldest rate in the table.
  final DateTime oldest;

  bool has(String currency) => perDollar.containsKey(currency);

  Map<String, Object?> toJson() => {
    'perDollar': perDollar,
    'oldest': oldest.toIso8601String(),
  };

  /// [minor] units of [from] in minor units of [to], rounded half up. Null if
  /// a rate is missing or the answer is too large to show exactly.
  int? convert(int minor, String from, String to) {
    if (from == to) return minor;
    final source = _parse(perDollar[from]);
    final target = _parse(perDollar[to]);
    if (source == null || target == null || minor < 0) return null;
    // minor / 10^fromDecimals / source * target * 10^toDecimals
    final top =
        BigInt.from(minor) *
        target.units *
        _ten(source.scale + currencyDecimals[to]!);
    final bottom = source.units * _ten(target.scale + currencyDecimals[from]!);
    final result = (top * BigInt.two + bottom) ~/ (bottom * BigInt.two);
    return result > BigInt.from(maxAmountMinor) ? null : result.toInt();
  }

  static BigInt _ten(int power) => BigInt.from(10).pow(power);

  /// Null unless [text] is a plain decimal above zero.
  static ({BigInt units, int scale})? _parse(String? text) {
    final match = RegExp(r'^(\d{1,12})(?:\.(\d{1,12}))?$')
        .firstMatch(text ?? '');
    if (match == null) return null;
    final fraction = match[2] ?? '';
    final units = BigInt.parse('${match[1]}$fraction');
    return units == BigInt.zero ? null : (units: units, scale: fraction.length);
  }
}

/// A round amount of [from] worth showing in [to], such as IDR 1000, and what
/// it comes to. Null if the rate is missing.
({int from, int to})? sampleRate(RateTable rates, String from, String to) {
  var minor = 1;
  for (var i = 0; i < currencyDecimals[from]!; i++) {
    minor *= 10;
  }
  for (var step = 0; step < 6; step++) {
    final result = rates.convert(minor, from, to);
    if (result == null) return null;
    if (result >= 100) return (from: minor, to: result);
    minor *= 10;
  }
  return null;
}
