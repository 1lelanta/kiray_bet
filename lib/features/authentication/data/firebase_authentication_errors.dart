import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/authentication_repository.dart';

/// Maps a Firebase Authentication error code to the failure the screens
/// understand.
AuthenticationFailure mapFirebaseAuthError(FirebaseAuthException error) {
  switch (error.code) {
    case 'email-already-in-use':
      return AuthenticationFailure.duplicateEmail;
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
    case 'invalid-email':
    case 'user-disabled':
      return AuthenticationFailure.invalidCredentials;
    case 'network-request-failed':
      return AuthenticationFailure.networkError;
    default:
      return AuthenticationFailure.unknown;
  }
}

/// Maps any other error (for example from Firestore) to a failure.
AuthenticationFailure mapStorageError(Object error) {
  if (error is AuthenticationException) return error.failure;

  if (error is FirebaseAuthException) return mapFirebaseAuthError(error);

  if (error is FirebaseException &&
      (error.code == 'unavailable' || error.code == 'deadline-exceeded')) {
    return AuthenticationFailure.networkError;
  }

  return AuthenticationFailure.unknown;
}
