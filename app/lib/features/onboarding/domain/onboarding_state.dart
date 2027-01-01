import 'dart:convert';

/// A local guest preference, never a credential or proof of identity.
class OnboardingState {
  const OnboardingState({
    this.notice = 0,
    this.terms = 0,
    this.language,
    this.currency,
    this.role,
  });

  static const noticeVersion = 1;
  static const termsVersion = 1;
  static const languages = ['en', 'hi', 'ar'];
  static const currencies = ['USD', 'INR', 'EUR', 'GBP', 'SGD', 'AED'];
  static const roles = ['seafarer', 'visitor'];

  final int notice;
  final int terms;
  final String? language;
  final String? currency;
  final String? role;

  bool get current => notice == noticeVersion && terms == termsVersion;

  static String? _choice(Object? value, List<String> allowed) =>
      value is String && allowed.contains(value) ? value : null;

  static OnboardingState decode(String? raw) {
    if (raw == null || raw.length > 1024) return const OnboardingState();
    try {
      final data = jsonDecode(raw);
      if (data is Map<String, dynamic>) {
        return OnboardingState(
          notice: data['notice'] is int ? data['notice'] as int : 0,
          terms: data['terms'] is int ? data['terms'] as int : 0,
          language: _choice(data['language'], languages),
          currency: _choice(data['currency'], currencies),
          role: _choice(data['role'], roles),
        );
      }
    } on FormatException {
      // An unreadable record requires a fresh decision.
    }
    return const OnboardingState();
  }

  String encode() => jsonEncode({
    'notice': notice,
    'terms': terms,
    if (language != null) 'language': language,
    if (currency != null) 'currency': currency,
    if (role != null) 'role': role,
  });
}
