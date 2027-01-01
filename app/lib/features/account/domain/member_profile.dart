enum Review { none, pending, verified, rejected, revoked }

enum Rank { deck, engine, electrical, catering, other }

class MemberProfile {
  const MemberProfile({
    required this.id,
    this.name = '',
    this.seafarer = false,
    this.rank,
    this.review = Review.none,
  });

  final String id;
  final String name;
  final bool seafarer;
  final Rank? rank;
  final Review review;

  bool get complete => validName(name);
  bool get verified => complete && seafarer && review == Review.verified;

  // Presentation only. A future posting endpoint must recheck on the server.
  bool get canPostAnonymously => verified;

  static bool validName(String input) {
    final value = input.trim();
    return value.isNotEmpty &&
        value.runes.length <= 100 &&
        RegExp(r'\p{L}', unicode: true).hasMatch(value) &&
        !RegExp(r'[\x00-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]').hasMatch(input);
  }

  factory MemberProfile.fromServer(Map<String, dynamic> row, String expected) {
    final name = row['name'];
    final role = row['role'];
    final rank = row['rank'];
    final status = row['verification'];
    if (row['id'] != expected || expected.isEmpty ||
        !Review.values.any((item) => item.name == status) ||
        (name != null && (name is! String || !validName(name))) ||
        (name == null ? role != null : role != 'visitor' && role != 'seafarer') ||
        (rank != null && (role != 'seafarer' ||
            !Rank.values.any((item) => item.name == rank))) ||
        (status != 'none' && role != 'seafarer')) {
      throw const FormatException('Invalid member record');
    }
    return MemberProfile(
      id: expected,
      name: (name as String?) ?? '',
      seafarer: role == 'seafarer',
      rank: rank == null ? null : Rank.values.byName(rank as String),
      review: Review.values.byName(status as String),
    );
  }
}
