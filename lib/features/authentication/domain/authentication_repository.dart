import 'user_profile.dart';

abstract interface class AuthenticationRepository {
  Future<UserProfile> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    String preferredLanguage = 'en',
  });

  Future<UserProfile> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<UserProfile?> restoreSession();

  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? preferredLanguage,
  });
}

class AuthenticationException implements Exception {
  const AuthenticationException(this.failure);

  final AuthenticationFailure failure;

  @override
  String toString() => failure.name;
}

enum AuthenticationFailure {
  duplicateEmail,
  invalidCredentials,
  signInRequired,
  unsupportedRole,
  networkError,
  unknown,
}
