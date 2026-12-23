import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../domain/authentication_repository.dart';
import '../domain/user_profile.dart';
import 'firebase_authentication_errors.dart';
import 'user_profile_firestore_mapper.dart';

/// [AuthenticationRepository] on Firebase Authentication (email and password)
/// and the Cloud Firestore `users` collection.
///
/// Firebase Authentication holds the account and the password. The profile
/// (name, phone, role, language) is the document `users/{uid}`. All errors are
/// reported as an [AuthenticationException].
class FirebaseAuthenticationRepository implements AuthenticationRepository {
  factory FirebaseAuthenticationRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    DateTime Function()? clock,
  }) => FirebaseAuthenticationRepository._(
    auth,
    firestore,
    clock ?? DateTime.now,
  );

  FirebaseAuthenticationRepository._(this._auth, this._firestore, this._clock);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final DateTime Function() _clock;

  UserProfile? _currentUser;

  UserProfile? getCurrentUser() => _currentUser;

  @override
  Future<UserProfile?> restoreSession() async {
    try {
      final user = await _auth.authStateChanges().first;

      if (user == null) {
        _currentUser = null;
        return null;
      }

      final profile = await _loadProfile(user.uid);

      if (profile == null) {
        // An account without a profile cannot be used: start from scratch.
        await _auth.signOut();
        _currentUser = null;
        return null;
      }

      return _currentUser = profile;
    } catch (error) {
      throw AuthenticationException(mapStorageError(error));
    }
  }

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    String preferredLanguage = 'en',
  }) async {
    if (role == UserRole.admin) {
      throw const AuthenticationException(
        AuthenticationFailure.unsupportedRole,
      );
    }

    final UserCredential credential;

    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(mapFirebaseAuthError(error));
    }

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw const AuthenticationException(AuthenticationFailure.unknown);
    }

    final profile = UserProfile(
      id: firebaseUser.uid,
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      role: role,
      preferredLanguage: _language(preferredLanguage),
      createdAt: _clock(),
    );

    try {
      await _firestore
          .collection(usersCollection)
          .doc(profile.id)
          .set(userProfileToFirestore(profile));
    } catch (error) {
      // Do not leave an account behind that has no profile.
      try {
        await firebaseUser.delete();
      } catch (cleanupError) {
        debugPrint(
          'Could not remove Firebase account after profile creation failed: '
          '$cleanupError',
        );
      }
      throw AuthenticationException(mapStorageError(error));
    }

    return _currentUser = profile;
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final UserCredential credential;

    try {
      credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthenticationException(mapFirebaseAuthError(error));
    }

    final uid = credential.user?.uid;

    if (uid == null) {
      throw const AuthenticationException(AuthenticationFailure.unknown);
    }

    final UserProfile? profile;

    try {
      profile = await _loadProfile(uid);
    } catch (error) {
      await _clearSessionAfterFailedSignIn();
      throw AuthenticationException(mapStorageError(error));
    }

    if (profile == null) {
      await _clearSessionAfterFailedSignIn();
      throw const AuthenticationException(AuthenticationFailure.unknown);
    }

    return _currentUser = profile;
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (error) {
      throw AuthenticationException(mapStorageError(error));
    } finally {
      _currentUser = null;
    }
  }

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? preferredLanguage,
  }) async {
    final current = _currentUser;

    if (current == null) {
      throw const AuthenticationException(AuthenticationFailure.signInRequired);
    }

    final updated = current.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      preferredLanguage: _language(
        preferredLanguage ?? current.preferredLanguage,
      ),
    );

    try {
      // Only the editable fields are written: role, email and creation time
      // can never change through this method.
      await _firestore.collection(usersCollection).doc(current.id).update({
        'name': updated.name,
        'phone': updated.phone,
        'preferredLanguage': updated.preferredLanguage,
      });
    } catch (error) {
      throw AuthenticationException(mapStorageError(error));
    }

    return _currentUser = updated;
  }

  Future<UserProfile?> _loadProfile(String uid) async {
    final snapshot = await _firestore
        .collection(usersCollection)
        .doc(uid)
        .get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) return null;

    return userProfileFromFirestore(uid, data);
  }

  Future<void> _clearSessionAfterFailedSignIn() async {
    try {
      await _auth.signOut();
    } catch (error) {
      debugPrint(
        'Could not clear Firebase session after failed sign-in: $error',
      );
    }
  }

  static String _language(String language) => language == 'am' ? 'am' : 'en';
}
