import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/authentication/data/firebase_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';

void main() {
  test(
    'Firebase Auth account and Firestore profile survive sign-out and sign-in',
    () async {
      final auth = MockFirebaseAuth();
      final firestore = FakeFirebaseFirestore();
      final repository = FirebaseAuthenticationRepository(
        auth: auth,
        firestore: firestore,
        clock: () => DateTime.utc(2026, 12, 1),
      );

      final registered = await repository.register(
        name: 'Hana Tesfaye',
        email: 'hana@example.com',
        phone: '0912345678',
        password: 'secret1',
        role: UserRole.owner,
        preferredLanguage: 'am',
      );

      await repository.signOut();
      final signedIn = await repository.signIn(
        email: 'hana@example.com',
        password: 'secret1',
      );

      expect(signedIn.copyWith(createdAt: registered.createdAt), registered);
      expect(
        signedIn.createdAt.isAtSameMomentAs(registered.createdAt),
        isTrue,
      );
      expect(auth.currentUser?.uid, registered.id);
      final restartedAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: registered.id),
      );
      final restartedRepository = FirebaseAuthenticationRepository(
        auth: restartedAuth,
        firestore: firestore,
      );
      final restored = await restartedRepository.restoreSession();
      expect(restored?.copyWith(createdAt: registered.createdAt), registered);
      expect(
        restored?.createdAt.isAtSameMomentAs(registered.createdAt),
        isTrue,
      );
    },
  );
}
