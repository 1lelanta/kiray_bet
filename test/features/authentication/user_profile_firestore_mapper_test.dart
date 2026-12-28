import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/authentication/data/user_profile_firestore_mapper.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';

final _profile = UserProfile(
  id: 'uid-1',
  name: 'Hana Tesfaye',
  email: 'hana@example.com',
  phone: '0912345678',
  role: UserRole.owner,
  preferredLanguage: 'am',
  createdAt: DateTime.utc(2026, 12, 1, 8),
);

void main() {
  test('a profile survives the round trip through a document', () {
    final read = userProfileFromFirestore(
      'uid-1',
      userProfileToFirestore(_profile),
    );

    expect(read.createdAt.isAtSameMomentAs(_profile.createdAt), isTrue);
    expect(read.copyWith(createdAt: _profile.createdAt), _profile);
  });

  test('the document never contains a password', () {
    final document = userProfileToFirestore(_profile);

    expect(document.keys, isNot(contains('password')));
    expect(document['role'], 'owner');
    expect(document['createdAt'], isA<Timestamp>());
  });

  test('the document ID becomes the profile ID', () {
    expect(
      userProfileFromFirestore(
        'other-uid',
        userProfileToFirestore(_profile),
      ).id,
      'other-uid',
    );
  });

  test('an unknown language falls back to English', () {
    final read = userProfileFromFirestore('uid-1', {
      ...userProfileToFirestore(_profile),
      'preferredLanguage': 'fr',
    });

    expect(read.preferredLanguage, 'en');
  });

  test('rejects a missing field', () {
    final document = {...userProfileToFirestore(_profile)}..remove('phone');

    expect(
      () => userProfileFromFirestore('uid-1', document),
      throwsFormatException,
    );
  });

  test('rejects an unknown role and a bad creation date', () {
    expect(
      () => userProfileFromFirestore('uid-1', {
        ...userProfileToFirestore(_profile),
        'role': 'superuser',
      }),
      throwsFormatException,
    );
    expect(
      () => userProfileFromFirestore('uid-1', {
        ...userProfileToFirestore(_profile),
        'createdAt': 'yesterday',
      }),
      throwsFormatException,
    );
  });
}
