import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/selected_language_provider.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';

class _FailingAuthRepository extends InMemoryAuthenticationRepository {
  bool failRestore = false;
  bool failUpdateProfile = false;
  bool failSignOut = false;

  @override
  Future<UserProfile?> restoreSession() async {
    if (failRestore) {
      throw const AuthenticationException(AuthenticationFailure.networkError);
    }
    return super.restoreSession();
  }

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? preferredLanguage,
  }) async {
    if (failUpdateProfile) {
      throw const AuthenticationException(AuthenticationFailure.networkError);
    }
    return super.updateProfile(
      name: name,
      phone: phone,
      preferredLanguage: preferredLanguage,
    );
  }

  @override
  Future<void> signOut() async {
    if (failSignOut) {
      throw const AuthenticationException(AuthenticationFailure.networkError);
    }
    return super.signOut();
  }
}

void main() {
  late InMemoryAuthenticationRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = InMemoryAuthenticationRepository();
    container = ProviderContainer(
      overrides: [
        authenticationRepositoryProvider.overrideWithValue(repository),
      ],
    );
  });

  tearDown(() => container.dispose());

  test(
    'current-user state changes on sign-in, profile update, and sign-out',
    () async {
      expect(await container.read(currentUserProvider.future), isNull);
      final user = await container
          .read(currentUserProvider.notifier)
          .signIn(email: 'owner@kiray.demo', password: 'Demo1234');

      expect(user.id, DemoIds.owner);
      expect(container.read(currentUserProvider).value, user);

      final updated = await container
          .read(currentUserProvider.notifier)
          .updateProfile(name: 'Updated Owner', phone: '0912345678');
      expect(container.read(currentUserProvider).value?.name, 'Updated Owner');

      await container.read(currentUserProvider.notifier).signOut();
      expect(container.read(currentUserProvider).value, isNull);
      expect(updated.phone, '0912345678');
    },
  );

  test('listing ID adapters follow the active tenant or owner role', () async {
    await container.read(currentUserProvider.future);
    expect(container.read(currentOwnerIdProvider), isNull);
    expect(container.read(currentTenantIdProvider), isNull);

    await container
        .read(currentUserProvider.notifier)
        .signIn(email: 'owner@kiray.demo', password: 'Demo1234');
    expect(container.read(currentOwnerIdProvider), DemoIds.owner);
    expect(container.read(currentTenantIdProvider), isNull);

    await container
        .read(currentUserProvider.notifier)
        .signIn(email: 'tenant@kiray.demo', password: 'Demo1234');
    expect(container.read(currentOwnerIdProvider), isNull);
    expect(container.read(currentTenantIdProvider), DemoIds.tenant);

    await container.read(currentUserProvider.notifier).signOut();
    expect(container.read(currentOwnerIdProvider), isNull);
    expect(container.read(currentTenantIdProvider), isNull);
  });

  test('language selection persists on the signed-in profile', () async {
    await container
        .read(currentUserProvider.notifier)
        .signIn(email: 'tenant@kiray.demo', password: 'Demo1234');

    container.read(selectedLanguageProvider.notifier).setLanguage('am');
    await pumpEventQueue();
    expect(container.read(selectedLanguageProvider), 'am');
    expect(container.read(currentUserProvider).value?.preferredLanguage, 'am');

    container.read(selectedLanguageProvider.notifier).setLanguage('en');
    await pumpEventQueue();
    expect(container.read(selectedLanguageProvider), 'en');
    expect(container.read(currentUserProvider).value?.preferredLanguage, 'en');
  });

  test('rejects languages outside English and Amharic', () {
    expect(
      () => container.read(selectedLanguageProvider.notifier).setLanguage('fr'),
      throwsArgumentError,
    );
  });

  test(
    'restoreSession networkError surfaces as AsyncError on currentUserProvider',
    () async {
      final failingRepo = _FailingAuthRepository()..failRestore = true;
      final failingContainer = ProviderContainer(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(failingRepo),
        ],
      );
      addTearDown(failingContainer.dispose);

      final sub = failingContainer.listen(currentUserProvider, (_, _) {});
      addTearDown(sub.close);
      await pumpEventQueue();

      final authState = failingContainer.read(currentUserProvider);
      expect(authState.hasError, isTrue);
      expect(authState.error, isA<AuthenticationException>());
    },
  );

  test(
    'failed async updateProfile rethrows and preserves existing user state',
    () async {
      final failingRepo = _FailingAuthRepository()..failUpdateProfile = true;
      final failingContainer = ProviderContainer(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(failingRepo),
        ],
      );
      addTearDown(failingContainer.dispose);

      final user = await failingContainer
          .read(currentUserProvider.notifier)
          .signIn(email: 'owner@kiray.demo', password: 'Demo1234');

      await expectLater(
        failingContainer
            .read(currentUserProvider.notifier)
            .updateProfile(name: 'New Name', phone: '0912345678'),
        throwsA(isA<AuthenticationException>()),
      );

      expect(failingContainer.read(currentUserProvider).value, user);
    },
  );

  test(
    'failed async signOut rethrows and preserves existing user state',
    () async {
      final failingRepo = _FailingAuthRepository()..failSignOut = true;
      final failingContainer = ProviderContainer(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(failingRepo),
        ],
      );
      addTearDown(failingContainer.dispose);

      final user = await failingContainer
          .read(currentUserProvider.notifier)
          .signIn(email: 'owner@kiray.demo', password: 'Demo1234');

      await expectLater(
        failingContainer.read(currentUserProvider.notifier).signOut(),
        throwsA(isA<AuthenticationException>()),
      );

      expect(failingContainer.read(currentUserProvider).value, user);
    },
  );
}
