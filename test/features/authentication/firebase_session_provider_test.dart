import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/authentication/data/firebase_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/data/user_profile_firestore_mapper.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

void main() {
  test('the session restored at start-up is the signed-in user', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore
        .collection(usersCollection)
        .doc('uid-1')
        .set(
          userProfileToFirestore(
            UserProfile(
              id: 'uid-1',
              name: 'Hana Tesfaye',
              email: 'hana@example.com',
              phone: '0912345678',
              role: UserRole.owner,
              createdAt: DateTime.utc(2026, 12, 1),
            ),
          ),
        );

    final user = _MockUser();
    when(() => user.uid).thenReturn('uid-1');

    final auth = _MockAuth();
    when(() => auth.authStateChanges())
        .thenAnswer((_) => Stream<User?>.value(user));

    final repository = FirebaseAuthenticationRepository(
      auth: auth,
      firestore: firestore,
    );

    final container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    final current = await container.read(currentUserProvider.future);

    expect(current?.id, 'uid-1');
    expect(current?.role, UserRole.owner);
  });
}
