/// Shares of [total] minor units that add up to it exactly. Leftover units go
/// one at a time to the first people.
Map<String, int> splitEqually(int total, List<String> people) {
  if (people.isEmpty) throw ArgumentError('No one to split between');
  final base = total ~/ people.length;
  final left = total.remainder(people.length);
  return {
    for (final (index, person) in people.indexed)
      person: base + (index < left ? 1 : 0),
  };
}

/// Whether typed shares are usable: none negative and together equal to [total].
bool sharesMatch(int total, Map<String, int> shares) =>
    shares.isNotEmpty &&
    shares.values.every((share) => share >= 0) &&
    shares.values.fold(0, (sum, share) => sum + share) == total;
