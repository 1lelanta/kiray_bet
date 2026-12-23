import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/authentication/data/firebase_authentication_errors.dart';
import 'package:kiray_bet/features/authentication/domain/authentication_repository.dart';

void main() {
  group('mapFirebaseAuthError', () {
    const expectations = {
      'email-already-in-use': AuthenticationFailure.duplicateEmail,
      'invalid-credential': AuthenticationFailure.invalidCredentials,
      'wrong-password': AuthenticationFailure.invalidCredentials,
      'user-not-found': AuthenticationFailure.invalidCredentials,
      'invalid-email': AuthenticationFailure.invalidCredentials,
      'user-disabled': AuthenticationFailure.invalidCredentials,
      'network-request-failed': AuthenticationFailure.networkError,
      'too-many-requests': AuthenticationFailure.unknown,
      'something-new': AuthenticationFailure.unknown,
    };

    expectations.forEach((code, failure) {
      test('$code becomes ${failure.name}', () {
        expect(
          mapFirebaseAuthError(FirebaseAuthException(code: code)),
          failure,
        );
      });
    });
  });

  group('mapStorageError', () {
    test('an unavailable Firestore is a network error', () {
      expect(
        mapStorageError(
          FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        ),
        AuthenticationFailure.networkError,
      );
      expect(
        mapStorageError(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'deadline-exceeded',
          ),
        ),
        AuthenticationFailure.networkError,
      );
    });

    test('other Firestore errors are unknown', () {
      expect(
        mapStorageError(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
        AuthenticationFailure.unknown,
      );
    });

    test('an authentication error keeps its meaning', () {
      expect(
        mapStorageError(FirebaseAuthException(code: 'network-request-failed')),
        AuthenticationFailure.networkError,
      );
      expect(
        mapStorageError(
          const AuthenticationException(AuthenticationFailure.duplicateEmail),
        ),
        AuthenticationFailure.duplicateEmail,
      );
    });

    test('anything else is unknown', () {
      expect(
        mapStorageError(StateError('boom')),
        AuthenticationFailure.unknown,
      );
    });
  });
}
