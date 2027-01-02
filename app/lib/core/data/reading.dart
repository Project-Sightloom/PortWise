/// A value from an outside service, with where and when it came from.
class Reading<T> {
  const Reading(
    this.value, {
    required this.source,
    required this.link,
    required this.fetchedAt,
  });

  final T value;
  final String source;

  /// The credit page the service asks for.
  final String link;
  final DateTime fetchedAt;
}
