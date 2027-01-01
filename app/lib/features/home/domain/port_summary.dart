class PortSummary {
  const PortSummary({required this.name, this.utcOffset, this.sample = false});

  final String name;

  /// Unknown when null. Never assume zero.
  final Duration? utcOffset;

  /// Made-up data for trying the screen. It must be labelled wherever shown.
  final bool sample;
}
