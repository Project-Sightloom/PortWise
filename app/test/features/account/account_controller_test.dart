import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/account/account_controller.dart';
import 'package:navyrix/features/account/domain/member_profile.dart';

void main() {
  test('Offline sample cannot self-approve or transfer a review', () async {
    final account = AccountController(allowSample: true);
    addTearDown(account.dispose);
    account.startSample();
    expect(account.signedIn, isTrue);
    await account.verification(withdraw: false);
    expect(account.profile!.review, Review.none);
    await account.save('Demo Sailor', true, Rank.deck);
    await account.verification(withdraw: false);
    expect(account.profile!.review, Review.pending);
    expect(account.profile!.verified, isFalse);
    await account.verification(withdraw: true);
    expect(account.profile!.review, Review.none);
    await account.verification(withdraw: false);
    await account.save('Other member', false, Rank.deck);
    expect(account.profile!.rank, isNull);
    expect(account.profile!.review, Review.none);
    await account.signOut();
    expect(account.profile, isNull);
    expect(account.signedIn, isFalse);
  });
}
