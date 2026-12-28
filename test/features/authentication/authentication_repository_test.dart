import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';

void main() {
  late InMemoryAuthenticationRepository repository;

  setUp(() {
    repository = InMemoryAuthenticationRepository(
      clock: () => DateTime.utc(2026, 1, 1),
    );
  });

  test(
    'seeds tenant, owner, and admin demo accounts with shared IDs',
    () async {
      final tenant = await repository.signIn(
        email: 'tenant@kiray.demo',
        password: InMemoryAuthenticationRepository.demoPassword,
      );
      expect(tenant.id, DemoIds.tenant);
      expect(tenant.role, UserRole.tenant);

      final owner = await repository.signIn(
        email: 'owner@kiray.demo',
        password: InMemoryAuthenticationRepository.demoPassword,
      );
      expect(owner.id, DemoIds.owner);
      expect(owner.role, UserRole.owner);

      final admin = await repository.signIn(
        email: 'admin@kiray.demo',
        password: InMemoryAuthenticationRepository.demoPassword,
      );
      expect(admin.id, DemoIds.admin);
      expect(admin.role, UserRole.admin);
    },
  );

  test('registers a tenant, signs them in, and restores session', () async {
    expect(await repository.restoreSession(), isNull);

    final user = await repository.register(
      name: '  Hana Tesfaye ',
      email: 'HANA@example.com',
      phone: '0912345678',
      password: 'secret1',
      role: UserRole.tenant,
    );

    expect(user.name, 'Hana Tesfaye');
    expect(user.email, 'hana@example.com');
    expect(user.phone, '0912345678');
    expect(await repository.restoreSession(), user);
  });

  test('rejects duplicate emails and public admin registration', () async {
    await expectLater(
      repository.register(
        name: 'Duplicate',
        email: ' TENANT@kiray.demo ',
        phone: '0912345678',
        password: 'secret1',
        role: UserRole.tenant,
      ),
      throwsA(
        isA<AuthenticationException>().having(
          (error) => error.failure,
          'failure',
          AuthenticationFailure.duplicateEmail,
        ),
      ),
    );
    await expectLater(
      repository.register(
        name: 'Admin',
        email: 'new-admin@example.com',
        phone: '0912345678',
        password: 'secret1',
        role: UserRole.admin,
      ),
      throwsA(isA<AuthenticationException>()),
    );
  });

  test('rejects wrong credentials and signs out', () async {
    await expectLater(
      repository.signIn(email: 'tenant@kiray.demo', password: 'incorrect'),
      throwsA(isA<AuthenticationException>()),
    );
    await repository.signIn(
      email: 'tenant@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );
    await repository.signOut();
    expect(await repository.restoreSession(), isNull);
  });

  test('updates shared profile fields and preferred language', () async {
    await repository.signIn(
      email: 'owner@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );
    final updated = await repository.updateProfile(
      name: 'Owner Updated',
      phone: '+251911111111',
      preferredLanguage: 'am',
    );

    expect(updated.name, 'Owner Updated');
    expect(updated.phone, '+251911111111');
    expect(updated.preferredLanguage, 'am');
    expect(await repository.restoreSession(), updated);
  });
}
