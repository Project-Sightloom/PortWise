/// A model estimate for the open sea near a port. Null means unknown.
class SeaHour {
  const SeaHour({
    required this.at,
    this.wave,
    this.waveFrom,
    this.wavePeriod,
    this.swell,
    this.swellPeriod,
    this.water,
    this.current,
  });

  factory SeaHour.fromJson(List<Object?> json) {
    double? number(int index) => (json[index] as num?)?.toDouble();
    return SeaHour(
      at: DateTime.fromMillisecondsSinceEpoch(json[0]! as int, isUtc: true),
      wave: number(1),
      waveFrom: number(2),
      wavePeriod: number(3),
      swell: number(4),
      swellPeriod: number(5),
      water: number(6),
      current: number(7),
    );
  }

  /// UTC.
  final DateTime at;

  /// Heights in metres, periods in seconds.
  final double? wave;
  final double? waveFrom;
  final double? wavePeriod;
  final double? swell;
  final double? swellPeriod;

  /// Degrees Celsius.
  final double? water;

  /// Knots.
  final double? current;

  List<Object?> toJson() => [
    at.millisecondsSinceEpoch,
    wave,
    waveFrom,
    wavePeriod,
    swell,
    swellPeriod,
    water,
    current,
  ];
}
