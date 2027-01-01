import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/account/domain/member_profile.dart';

void main() {
  test('Allows international names and rejects invisible or malformed input', () {
    for (final name in ['李', 'मैत्री', 'نُور', 'Ana-María O’Neil']) {
      expect(MemberProfile.validName(name), isTrue);
    }
    for (final name in ['', '   ', '1234', 'A\nB', '\u202Etest', 'x' * 101]) {
      expect(MemberProfile.validName(name), isFalse);
    }
  });

  test('A role or pending application never unlocks a badge', () {
    for (final state in Review.values) {
      final profile = MemberProfile(
        id: 'one',
        name: 'Sample',
        seafarer: true,
        review: state,
      );
      expect(profile.canPostAnonymously, state == Review.verified);
    }
    expect(
      const MemberProfile(id: 'two', name: 'A', review: Review.verified)
          .canPostAnonymously,
      isFalse,
    );
  });

  test('Rejects cross-account data and unknown review values', () {
    final record = <String, dynamic>{
      'id': 'one',
      'name': 'A',
      'role': 'seafarer',
      'verification': 'verified',
    };
    expect(() => MemberProfile.fromServer(record, 'two'), throwsFormatException);
    record['verification'] = 'admin';
    expect(() => MemberProfile.fromServer(record, 'one'), throwsFormatException);
  });
}
