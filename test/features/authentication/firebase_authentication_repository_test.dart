import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/authentication/data/firebase_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/data/user_profile_firestore_mapper.dart';
import 'package:kiray_bet/features/authentication/domain/authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockCredential extends Mock implements UserCredential {}

/// A Firestore that works until [offline] is set, and then cannot be reached.
class _FlakyFirestore extends FakeFirebaseFirestore {
  bool offline = false;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    if (offline) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return super.collection(path);
  }
}

/// A Firestore that cannot be reached at all.
class _OfflineFirestore extends _FlakyFirestore {
  _OfflineFirestore() {
    offline = true;
  }
}

Matcher _failsWith(AuthenticationFailure failure) => throwsA(
  isA<AuthenticationException>().having((e) => e.failure, 'failure', failure),
);

void main() {
  late _MockAuth auth;
  late _MockUser firebaseUser;
  late _MockCredential credential;
  late _FlakyFirestore firestore;
  late FirebaseAuthenticationRepository repository;

  final now = DateTime.utc(2026, 12, 10, 9);

  UserProfile profile({UserRole role = UserRole.tenant}) => UserProfile(
    id: 'uid-1',
    name: 'Hana Tesfaye',
    email: 'hana@example.com',
    phone: '0912345678',
    role: role,
    createdAt: now,
  );

  Future<void> storeProfile([UserProfile? value]) => firestore
      .collection(usersCollection)
      .doc('uid-1')
      .set(userProfileToFirestore(value ?? profile()));

  setUp(() {
    auth = _MockAuth();
    firebaseUser = _MockUser();
    credential = _MockCredential();
    firestore = _FlakyFirestore();

    when(() => firebaseUser.uid).thenReturn('uid-1');
    when(() => firebaseUser.delete()).thenAnswer((_) async {});
    when(() => credential.user).thenReturn(firebaseUser);
    when(() => auth.signOut()).thenAnswer((_) async {});
    when(
      () => auth.createUserWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => credential);
    when(
      () => auth.signInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => credential);

    repository = FirebaseAuthenticationRepository(
      auth: auth,
      firestore: firestore,
      clock: () => now,
    );
  });

  group('register', () {
    test('creates the account and the profile document', () async {
      final user = await repository.register(
        name: '  Hana Tesfaye ',
        email: ' HANA@example.com ',
        phone: ' 0912345678 ',
        password: 'secret1',
        role: UserRole.owner,
        preferredLanguage: 'am',
      );

      expect(user.id, 'uid-1');
      expect(user.name, 'Hana Tesfaye');
      expect(user.email, 'hana@example.com');
      expect(user.role, UserRole.owner);
      expect(user.preferredLanguage, 'am');
      expect(repository.getCurrentUser(), user);

      verify(
        () => auth.createUserWithEmailAndPassword(
          email: 'HANA@example.com',
          password: 'secret1',
        ),
      ).called(1);

      final document = await firestore
          .collection(usersCollection)
          .doc('uid-1')
          .get();

      expect(document.data()?['role'], 'owner');
      expect(document.data(), isNot(contains('password')));
    });

    test('does not allow an admin account', () async {
      await expectLater(
        repository.register(
          name: 'Admin',
          email: 'admin@example.com',
          phone: '0912345678',
          password: 'secret1',
          role: UserRole.admin,
        ),
        _failsWith(AuthenticationFailure.unsupportedRole),
      );

      verifyNever(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });

    test('reports an email that is already in use', () async {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      await expectLater(
        repository.register(
          name: 'Hana',
          email: 'hana@example.com',
          phone: '0912345678',
          password: 'secret1',
          role: UserRole.tenant,
        ),
        _failsWith(AuthenticationFailure.duplicateEmail),
      );
      expect(repository.getCurrentUser(), isNull);
    });

    test('removes the new account when the profile cannot be stored', () async {
      repository = FirebaseAuthenticationRepository(
        auth: auth,
        firestore: _OfflineFirestore(),
        clock: () => now,
      );

      await expectLater(
        repository.register(
          name: 'Hana',
          email: 'hana@example.com',
          phone: '0912345678',
          password: 'secret1',
          role: UserRole.tenant,
        ),
        _failsWith(AuthenticationFailure.networkError),
      );

      verify(() => firebaseUser.delete()).called(1);
      expect(repository.getCurrentUser(), isNull);
    });
  });

  group('signIn', () {
    test('signs in and loads the profile', () async {
      await storeProfile(profile(role: UserRole.owner));

      final user = await repository.signIn(
        email: 'hana@example.com',
        password: 'secret1',
      );

      expect(user.id, 'uid-1');
      expect(user.role, UserRole.owner);
      expect(repository.getCurrentUser(), user);
    });

    test('reports wrong credentials', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'wrong-password'));

      await expectLater(
        repository.signIn(email: 'hana@example.com', password: 'nope'),
        _failsWith(AuthenticationFailure.invalidCredentials),
      );
      expect(repository.getCurrentUser(), isNull);
    });

    test('reports a network problem', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      await expectLater(
        repository.signIn(email: 'hana@example.com', password: 'secret1'),
        _failsWith(AuthenticationFailure.networkError),
      );
    });

    test('signs out again when the account has no profile', () async {
      await expectLater(
        repository.signIn(email: 'hana@example.com', password: 'secret1'),
        _failsWith(AuthenticationFailure.unknown),
      );

      verify(() => auth.signOut()).called(1);
      expect(repository.getCurrentUser(), isNull);
    });

    test('signs out again when the profile cannot be loaded', () async {
      repository = FirebaseAuthenticationRepository(
        auth: auth,
        firestore: _OfflineFirestore(),
      );

      await expectLater(
        repository.signIn(email: 'hana@example.com', password: 'secret1'),
        _failsWith(AuthenticationFailure.networkError),
      );

      verify(() => auth.signOut()).called(1);
    });
  });

  group('signOut', () {
    test('signs out of Firebase and forgets the user', () async {
      await storeProfile();
      await repository.signIn(email: 'hana@example.com', password: 'secret1');

      await repository.signOut();

      verify(() => auth.signOut()).called(1);
      expect(repository.getCurrentUser(), isNull);
    });
  });

  group('restoreSession', () {
    test('returns null when nobody is signed in', () async {
      when(() => auth.authStateChanges()).thenAnswer(
        (_) => Stream<User?>.value(null),
      );

      expect(await repository.restoreSession(), isNull);
      expect(repository.getCurrentUser(), isNull);
    });

    test('restores the user and the profile of a saved session', () async {
      await storeProfile();
      when(() => auth.authStateChanges()).thenAnswer(
        (_) => Stream<User?>.value(firebaseUser),
      );

      final user = await repository.restoreSession();

      expect(user?.id, 'uid-1');
      expect(repository.getCurrentUser(), user);
    });

    test('starts signed out when the saved account has no profile', () async {
      when(() => auth.authStateChanges()).thenAnswer(
        (_) => Stream<User?>.value(firebaseUser),
      );

      expect(await repository.restoreSession(), isNull);
      verify(() => auth.signOut()).called(1);
    });

    test('reports a profile that cannot be loaded', () async {
      when(() => auth.authStateChanges()).thenAnswer(
        (_) => Stream<User?>.value(firebaseUser),
      );
      repository = FirebaseAuthenticationRepository(
        auth: auth,
        firestore: _OfflineFirestore(),
      );

      await expectLater(
        repository.restoreSession(),
        _failsWith(AuthenticationFailure.networkError),
      );
    });
  });

  group('updateProfile', () {
    setUp(() async {
      await storeProfile();
      await repository.signIn(email: 'hana@example.com', password: 'secret1');
    });

    test('changes the editable fields only', () async {
      final updated = await repository.updateProfile(
        name: '  New Name ',
        phone: '0911111111',
        preferredLanguage: 'am',
      );

      expect(updated.name, 'New Name');
      expect(updated.preferredLanguage, 'am');
      expect(repository.getCurrentUser(), updated);

      final data = (await firestore
              .collection(usersCollection)
              .doc('uid-1')
              .get())
          .data();

      expect(data?['name'], 'New Name');
      expect(data?['phone'], '0911111111');
      expect(data?['preferredLanguage'], 'am');
      expect(data?['role'], 'tenant');
      expect(data?['email'], 'hana@example.com');
    });

    test('keeps the language when none is given', () async {
      final updated = await repository.updateProfile(
        name: 'Hana',
        phone: '0912345678',
      );

      expect(updated.preferredLanguage, 'en');
    });

    test('requires a signed-in user', () async {
      await repository.signOut();

      await expectLater(
        repository.updateProfile(name: 'Nobody', phone: '0912345678'),
        _failsWith(AuthenticationFailure.signInRequired),
      );
    });

    test('keeps the current user when the update fails', () async {
      final before = repository.getCurrentUser();

      firestore.offline = true;

      await expectLater(
        repository.updateProfile(name: 'Changed', phone: '0900000000'),
        _failsWith(AuthenticationFailure.networkError),
      );

      expect(repository.getCurrentUser(), before);
    });
  });
}
