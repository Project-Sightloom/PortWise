/// Local reads never imply that missing data is verified or current.
sealed class LocalReadResult<T> {
  const LocalReadResult();
}

final class LocalData<T> extends LocalReadResult<T> {
  const LocalData(this.value, {required this.source, required this.verifiedAt});

  final T value;
  final String source;
  final DateTime verifiedAt;
}

final class LocalUnavailable<T> extends LocalReadResult<T> {
  const LocalUnavailable();
}
