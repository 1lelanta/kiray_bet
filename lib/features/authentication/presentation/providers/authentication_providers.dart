import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/in_memory_authentication_repository.dart';
import '../../domain/authentication_repository.dart';
import '../../domain/user_profile.dart';

final authenticationRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => InMemoryAuthenticationRepository(),
);

final currentUserProvider =
    AsyncNotifierProvider<CurrentUserNotifier, UserProfile?>(
      CurrentUserNotifier.new,
    );

class CurrentUserNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    try {
      return await ref.read(authenticationRepositoryProvider).restoreSession();
    } catch (_) {
      return null;
    }
  }

  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final user = await ref
        .read(authenticationRepositoryProvider)
        .signIn(email: email, password: password);
    if (ref.mounted) state = AsyncData(user);
    return user;
  }

  Future<UserProfile> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    String preferredLanguage = 'en',
  }) async {
    final user = await ref
        .read(authenticationRepositoryProvider)
        .register(
          name: name,
          email: email,
          phone: phone,
          password: password,
          role: role,
          preferredLanguage: preferredLanguage,
        );
    if (ref.mounted) state = AsyncData(user);
    return user;
  }

  Future<void> signOut() async {
    await ref.read(authenticationRepositoryProvider).signOut();
    if (ref.mounted) state = const AsyncData(null);
  }

  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? preferredLanguage,
  }) async {
    final user = await ref
        .read(authenticationRepositoryProvider)
        .updateProfile(
          name: name,
          phone: phone,
          preferredLanguage: preferredLanguage,
        );
    if (ref.mounted) state = AsyncData(user);
    return user;
  }
}
