import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';
import 'package:kiray_bet/features/profile/data/in_memory_profile_repository.dart';

void main() {
  late InMemoryAuthenticationRepository authentication;
  late InMemoryProfileRepository repository;

  setUp(() {
    authentication = InMemoryAuthenticationRepository();
    repository = InMemoryProfileRepository(authentication);
  });

  test('current profile is null until a user signs in', () async {
    expect(await repository.getCurrentProfile(), isNull);

    await authentication.signIn(
      email: 'owner@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );

    expect((await repository.getCurrentProfile())?.id, DemoIds.owner);
  });

  test('update delegates to authentication and keeps email and role', () async {
    final before = await authentication.signIn(
      email: 'tenant@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );
    await authentication.updateProfile(
      name: before.name,
      phone: before.phone,
      preferredLanguage: 'am',
    );

    final updated = await repository.updateProfile(
      name: '  Abebe Kebede ',
      phone: ' 0912345678 ',
    );

    expect(updated.name, 'Abebe Kebede');
    expect(updated.phone, '0912345678');
    expect(updated.id, before.id);
    expect(updated.email, before.email);
    expect(updated.role, UserRole.tenant);
    expect(updated.preferredLanguage, 'am');
    expect(await authentication.restoreSession(), updated);
    expect(await repository.getCurrentProfile(), updated);
  });

  test('update without a signed-in user fails with signInRequired', () async {
    await expectLater(
      repository.updateProfile(name: 'Nobody', phone: '0912345678'),
      throwsA(
        isA<AuthenticationException>().having(
          (exception) => exception.failure,
          'failure',
          AuthenticationFailure.signInRequired,
        ),
      ),
    );
  });
}
