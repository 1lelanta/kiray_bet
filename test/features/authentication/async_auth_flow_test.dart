import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/app.dart';
import 'package:kiray_bet/core/localization/common_strings.dart';
import 'package:kiray_bet/features/authentication/domain/authentication_repository.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';
import 'package:kiray_bet/features/authentication/presentation/authentication_strings.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/screens/login_screen.dart';
import 'package:kiray_bet/features/authentication/presentation/screens/registration_screen.dart';
import 'package:kiray_bet/features/authentication/presentation/screens/splash_language_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listings_screen.dart';
import 'package:kiray_bet/features/onboarding/data/in_memory_onboarding_repository.dart';
import 'package:kiray_bet/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:kiray_bet/features/profile/presentation/screens/my_listings_screen.dart';
import 'package:kiray_bet/features/report/presentation/screens/moderation_screen.dart';

class _ControlledAuthRepository implements AuthenticationRepository {
  Completer<UserProfile?>? restoreCompleter;
  Completer<UserProfile>? signInCompleter;
  Completer<UserProfile>? registerCompleter;

  @override
  Future<UserProfile?> restoreSession() {
    if (restoreCompleter != null) {
      return restoreCompleter!.future;
    }
    return Future.value(null);
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) => (signInCompleter = Completer<UserProfile>()).future;

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    String preferredLanguage = 'en',
  }) => (registerCompleter = Completer<UserProfile>()).future;

  @override
  Future<void> signOut() async {}

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String phone,
    String? preferredLanguage,
  }) {
    throw const AuthenticationException(AuthenticationFailure.signInRequired);
  }
}

void main() {
  final demoTenant = UserProfile(
    id: 'tenant-demo',
    name: 'Demo Tenant',
    email: 'tenant@kiray.demo',
    phone: '+251900000001',
    role: UserRole.tenant,
    preferredLanguage: 'en',
    createdAt: DateTime.utc(2026, 1, 1),
  );
  final demoOwner = UserProfile(
    id: 'owner-demo',
    name: 'Demo Owner',
    email: 'owner@kiray.demo',
    phone: '+251900000002',
    role: UserRole.owner,
    preferredLanguage: 'en',
    createdAt: DateTime.utc(2026, 1, 1),
  );
  final demoAdmin = UserProfile(
    id: 'admin-demo',
    name: 'Demo Admin',
    email: 'admin@kiray.demo',
    phone: '+251900000003',
    role: UserRole.admin,
    preferredLanguage: 'en',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  testWidgets('router shows loading state until restoreSession completes', (
    tester,
  ) async {
    final repo = _ControlledAuthRepository()
      ..restoreCompleter = Completer<UserProfile?>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
          authenticationRepositoryProvider.overrideWithValue(repo),
        ],
        child: const KirayBetApp(),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('session-loading-screen')), findsOneWidget);
    expect(find.text(AuthenticationStrings.restoringSession), findsOneWidget);

    repo.restoreCompleter!.complete(demoTenant);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('session-loading-screen')), findsNothing);
    expect(find.byType(ListingsScreen), findsOneWidget);
  });

  testWidgets('router opens splash when restoreSession returns null', (
    tester,
  ) async {
    final repo = _ControlledAuthRepository()
      ..restoreCompleter = Completer<UserProfile?>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
          authenticationRepositoryProvider.overrideWithValue(repo),
        ],
        child: const KirayBetApp(),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('session-loading-screen')), findsOneWidget);

    repo.restoreCompleter!.complete(null);
    await tester.pumpAndSettle();

    expect(find.byType(SplashLanguageScreen), findsOneWidget);
  });

  testWidgets(
    'login disables button with loading indicator and shows network error',
    (tester) async {
      final repo = _ControlledAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingRepositoryProvider.overrideWithValue(
              InMemoryOnboardingRepository(hasSeenOnboarding: true),
            ),
            authenticationRepositoryProvider.overrideWithValue(repo),
          ],
          child: const KirayBetApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('entry-continue')));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.email)),
        'tenant@kiray.demo',
      );
      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.password)),
        'Demo1234',
      );
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pump();

      expect(find.text(AuthenticationStrings.signingIn), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('login-submit')))
            .onPressed,
        isNull,
      );

      repo.signInCompleter!.completeError(
        const AuthenticationException(AuthenticationFailure.networkError),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byKey(const Key('login-error')), findsOneWidget);
      expect(find.text(AuthenticationStrings.networkError), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('login-submit')))
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'registration disables button while pending and shows network error',
    (tester) async {
      final repo = _ControlledAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingRepositoryProvider.overrideWithValue(
              InMemoryOnboardingRepository(hasSeenOnboarding: true),
            ),
            authenticationRepositoryProvider.overrideWithValue(repo),
          ],
          child: const KirayBetApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('entry-continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AuthenticationStrings.noAccount));
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.name)),
        'Test User',
      );
      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.email)),
        'new@kiray.demo',
      );
      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.phone)),
        '0912345678',
      );
      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.password)),
        'secret1',
      );
      await tester.ensureVisible(find.byKey(const Key('registration-submit')));
      await tester.tap(find.byKey(const Key('registration-submit')));
      await tester.pump();

      expect(find.text(AuthenticationStrings.creatingAccount), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('registration-submit')))
            .onPressed,
        isNull,
      );

      repo.registerCompleter!.completeError(
        const AuthenticationException(AuthenticationFailure.networkError),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RegistrationScreen), findsOneWidget);
      expect(find.byKey(const Key('registration-error')), findsOneWidget);
      expect(find.text(AuthenticationStrings.networkError), findsOneWidget);
    },
  );

  testWidgets(
    'router exits loading screen and shows error view when restoreSession throws networkError',
    (tester) async {
      final repo = _ControlledAuthRepository()
        ..restoreCompleter = Completer<UserProfile?>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingRepositoryProvider.overrideWithValue(
              InMemoryOnboardingRepository(hasSeenOnboarding: true),
            ),
            authenticationRepositoryProvider.overrideWithValue(repo),
          ],
          child: const KirayBetApp(),
        ),
      );
      await tester.pump();
      expect(find.byKey(const Key('session-loading-screen')), findsOneWidget);

      repo.restoreCompleter!.completeError(
        const AuthenticationException(AuthenticationFailure.networkError),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('session-loading-screen')), findsNothing);
      expect(find.byKey(const Key('session-error-screen')), findsOneWidget);
      expect(find.text(AuthenticationStrings.networkError), findsOneWidget);

      repo.restoreCompleter = Completer<UserProfile?>();
      await tester.tap(find.text(CommonStrings.tryAgain));
      await tester.pump();
      expect(find.byKey(const Key('session-loading-screen')), findsOneWidget);

      repo.restoreCompleter!.complete(demoTenant);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('session-error-screen')), findsNothing);
      expect(find.byType(ListingsScreen), findsOneWidget);
    },
  );

  testWidgets('router restores owner session to MyListingsScreen', (
    tester,
  ) async {
    final repo = _ControlledAuthRepository()
      ..restoreCompleter = Completer<UserProfile?>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
          authenticationRepositoryProvider.overrideWithValue(repo),
        ],
        child: const KirayBetApp(),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('session-loading-screen')), findsOneWidget);

    repo.restoreCompleter!.complete(demoOwner);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('session-loading-screen')), findsNothing);
    expect(find.byType(MyListingsScreen), findsOneWidget);
  });

  testWidgets('router restores admin session to ModerationScreen', (
    tester,
  ) async {
    final repo = _ControlledAuthRepository()
      ..restoreCompleter = Completer<UserProfile?>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
          authenticationRepositoryProvider.overrideWithValue(repo),
        ],
        child: const KirayBetApp(),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('session-loading-screen')), findsOneWidget);

    repo.restoreCompleter!.complete(demoAdmin);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('session-loading-screen')), findsNothing);
    expect(find.byType(ModerationScreen), findsOneWidget);
  });

  testWidgets('login displays invalidCredentials error and re-enables submit', (
    tester,
  ) async {
    final repo = _ControlledAuthRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
          authenticationRepositoryProvider.overrideWithValue(repo),
        ],
        child: const KirayBetApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('entry-continue')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(Key(AuthenticationStrings.email)),
      'tenant@kiray.demo',
    );
    await tester.enterText(
      find.byKey(Key(AuthenticationStrings.password)),
      'wrongpass',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();

    repo.signInCompleter!.completeError(
      const AuthenticationException(AuthenticationFailure.invalidCredentials),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byKey(const Key('login-error')), findsOneWidget);
    expect(find.text(AuthenticationStrings.invalidCredentials), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('login-submit')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'registration displays duplicateEmail error and re-enables submit',
    (tester) async {
      final repo = _ControlledAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingRepositoryProvider.overrideWithValue(
              InMemoryOnboardingRepository(hasSeenOnboarding: true),
            ),
            authenticationRepositoryProvider.overrideWithValue(repo),
          ],
          child: const KirayBetApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('entry-continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AuthenticationStrings.noAccount));
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.name)),
        'Existing User',
      );
      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.email)),
        'tenant@kiray.demo',
      );
      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.phone)),
        '0912345678',
      );
      await tester.enterText(
        find.byKey(Key(AuthenticationStrings.password)),
        'secret1',
      );
      await tester.ensureVisible(find.byKey(const Key('registration-submit')));
      await tester.tap(find.byKey(const Key('registration-submit')));
      await tester.pump();

      repo.registerCompleter!.completeError(
        const AuthenticationException(AuthenticationFailure.duplicateEmail),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RegistrationScreen), findsOneWidget);
      expect(find.byKey(const Key('registration-error')), findsOneWidget);
      expect(find.text(AuthenticationStrings.duplicateEmail), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('registration-submit')))
            .onPressed,
        isNotNull,
      );
    },
  );
}
