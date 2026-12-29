import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/app.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/selected_language_provider.dart';
import 'package:kiray_bet/features/authentication/presentation/screens/splash_language_screen.dart';
import 'package:kiray_bet/features/listings/domain/listing_filter.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_providers.dart';
import 'package:kiray_bet/features/onboarding/data/shared_preferences_onboarding_repository.dart';
import 'package:kiray_bet/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:kiray_bet/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:kiray_bet/features/profile/data/in_memory_settings_repository.dart';
import 'package:kiray_bet/features/profile/data/shared_preferences_settings_repository.dart';
import 'package:kiray_bet/features/profile/domain/app_settings.dart';
import 'package:kiray_bet/features/profile/presentation/providers/app_settings_provider.dart';
import 'package:kiray_bet/features/profile/presentation/providers/theme_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SharedPreferencesSettingsRepository', () {
    test('returns defaults when storage is empty', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = SharedPreferencesSettingsRepository(prefs);

      expect(repository.load(), const AppSettings());
      expect(repository.loadLanguage(), 'en');
      expect(repository.loadLastFilter(), const ListingFilter());
    });

    test(
      'persists theme, notifications, language and filter across restart',
      () async {
        SharedPreferences.setMockInitialValues({});
        final firstPrefs = await SharedPreferences.getInstance();
        final firstRepo = SharedPreferencesSettingsRepository(firstPrefs);

        const savedSettings = AppSettings(
          themePreference: AppThemePreference.dark,
          notificationsEnabled: false,
        );
        const savedFilter = ListingFilter(
          subCity: 'Bole',
          neighbourhood: 'Atlas',
          minRent: 10000,
          maxRent: 35000,
          bedrooms: 2,
          amenities: ['Parking', 'Water'],
          sortOrder: ListingSortOrder.rentLowToHigh,
        );

        await firstRepo.save(savedSettings);
        await firstRepo.saveLanguage('am');
        await firstRepo.saveLastFilter(savedFilter);

        // Simulate restart by obtaining a fresh instance and repository.
        final restartedPrefs = await SharedPreferences.getInstance();
        final restartedRepo = SharedPreferencesSettingsRepository(
          restartedPrefs,
        );

        expect(restartedRepo.load(), savedSettings);
        expect(restartedRepo.loadLanguage(), 'am');
        expect(restartedRepo.loadLastFilter(), savedFilter);
      },
    );

    test('falls back to defaults on corrupt stored values', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesSettingsRepository.themePreferenceKey: 'neon',
        SharedPreferencesSettingsRepository.languageCodeKey: 'fr',
        SharedPreferencesSettingsRepository.lastFilterKey: '{not-valid-json',
      });
      final prefs = await SharedPreferences.getInstance();
      final repository = SharedPreferencesSettingsRepository(prefs);

      expect(repository.load(), const AppSettings());
      expect(repository.loadLanguage(), 'en');
      expect(repository.loadLastFilter(), const ListingFilter());
    });

    test('providers restore theme, notifications, signed-out language and filter after restart', () async {
      SharedPreferences.setMockInitialValues({});
      final firstPrefs = await SharedPreferences.getInstance();
      final firstContainer = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            SharedPreferencesSettingsRepository(firstPrefs),
          ),
        ],
      );

      firstContainer
          .read(appSettingsProvider.notifier)
          .setThemePreference(AppThemePreference.light);
      firstContainer
          .read(appSettingsProvider.notifier)
          .setNotificationsEnabled(false);
      firstContainer.read(selectedLanguageProvider.notifier).setLanguage('am');
      const filter = ListingFilter(
        subCity: 'Yeka',
        bedrooms: 3,
        sortOrder: ListingSortOrder.rentHighToLow,
      );
      firstContainer.read(listingFilterProvider.notifier).update(filter);
      await pumpEventQueue();
      firstContainer.dispose();

      final secondPrefs = await SharedPreferences.getInstance();
      final secondContainer = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            SharedPreferencesSettingsRepository(secondPrefs),
          ),
        ],
      );
      addTearDown(secondContainer.dispose);

      expect(
        secondContainer.read(appSettingsProvider),
        const AppSettings(
          themePreference: AppThemePreference.light,
          notificationsEnabled: false,
        ),
      );
      expect(secondContainer.read(themeModeProvider), ThemeMode.light);
      expect(secondContainer.read(selectedLanguageProvider), 'am');
      expect(secondContainer.read(listingFilterProvider), filter);

      secondContainer.read(listingFilterProvider.notifier).reset();
      await pumpEventQueue();
      final afterResetPrefs = await SharedPreferences.getInstance();
      expect(
        SharedPreferencesSettingsRepository(afterResetPrefs).loadLastFilter(),
        const ListingFilter(),
      );
    });

    test(
      'persists selected language after signing out and restarting',
      () async {
        SharedPreferences.setMockInitialValues({});
        final firstPrefs = await SharedPreferences.getInstance();
        final firstContainer = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SharedPreferencesSettingsRepository(firstPrefs),
            ),
          ],
        );

        await firstContainer
            .read(currentUserProvider.notifier)
            .signIn(email: 'tenant@kiray.demo', password: 'Demo1234');
        await firstContainer
            .read(selectedLanguageProvider.notifier)
            .setLanguage('am');
        expect(firstContainer.read(selectedLanguageProvider), 'am');

        await firstContainer.read(currentUserProvider.notifier).signOut();
        expect(firstContainer.read(selectedLanguageProvider), 'am');
        await pumpEventQueue();
        firstContainer.dispose();

        final restartedPrefs = await SharedPreferences.getInstance();
        final restartedContainer = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SharedPreferencesSettingsRepository(restartedPrefs),
            ),
          ],
        );
        addTearDown(restartedContainer.dispose);

        expect(restartedContainer.read(selectedLanguageProvider), 'am');
      },
    );

    test(
      'persists latest filter when changed rapidly across restart',
      () async {
        SharedPreferences.setMockInitialValues({});
        final firstPrefs = await SharedPreferences.getInstance();
        final firstContainer = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SharedPreferencesSettingsRepository(firstPrefs),
            ),
          ],
        );

        const firstFilter = ListingFilter(subCity: 'Bole', bedrooms: 1);
        const secondFilter = ListingFilter(subCity: 'Yeka', bedrooms: 2);
        const latestFilter = ListingFilter(
          subCity: 'Kirkos',
          neighbourhood: 'Kazanchis',
          minRent: 15000,
          maxRent: 40000,
          bedrooms: 3,
          sortOrder: ListingSortOrder.rentHighToLow,
        );

        final notifier = firstContainer.read(listingFilterProvider.notifier);
        notifier.update(firstFilter);
        notifier.update(secondFilter);
        notifier.update(latestFilter);
        await pumpEventQueue();
        firstContainer.dispose();

        final restartedPrefs = await SharedPreferences.getInstance();
        final restartedContainer = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SharedPreferencesSettingsRepository(restartedPrefs),
            ),
          ],
        );
        addTearDown(restartedContainer.dispose);

        expect(restartedContainer.read(listingFilterProvider), latestFilter);
      },
    );

    test(
      'serializes rapid filter writes so the latest filter always wins',
      () async {
        final repo = _DelayedSettingsRepository();
        final container = ProviderContainer(
          overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        const first = ListingFilter(subCity: 'Bole');
        const second = ListingFilter(subCity: 'Yeka');
        final notifier = container.read(listingFilterProvider.notifier);

        final firstWrite = notifier.update(first);
        final secondWrite = notifier.update(second);
        await pumpEventQueue();

        // Second write must wait for the first write to complete.
        expect(repo.savedFilters, isEmpty);
        expect(repo.completers, hasLength(1));

        repo.completers.first.complete();
        await firstWrite;
        expect(repo.savedFilters, [first]);

        repo.completers[1].complete();
        await secondWrite;
        expect(repo.savedFilters, [first, second]);
        expect(repo.loadLastFilter(), second);
      },
    );
  });

  group('SharedPreferencesOnboardingRepository', () {
    test('persists onboarding-seen flag across restart', () async {
      SharedPreferences.setMockInitialValues({});
      final firstPrefs = await SharedPreferences.getInstance();
      final firstRepo = SharedPreferencesOnboardingRepository(firstPrefs);
      expect(firstRepo.getState().hasSeenOnboarding, isFalse);

      firstRepo.markSeen();
      await pumpEventQueue();

      final restartedPrefs = await SharedPreferences.getInstance();
      final restartedRepo = SharedPreferencesOnboardingRepository(
        restartedPrefs,
      );
      expect(restartedRepo.getState().hasSeenOnboarding, isTrue);
    });

    testWidgets('skips onboarding on relaunch when already seen', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesOnboardingRepository.hasSeenOnboardingKey: true,
        SharedPreferencesSettingsRepository.languageCodeKey: 'am',
      });
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SharedPreferencesSettingsRepository(prefs),
            ),
            onboardingRepositoryProvider.overrideWithValue(
              SharedPreferencesOnboardingRepository(prefs),
            ),
          ],
          child: const KirayBetApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.byType(SplashLanguageScreen), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SplashLanguageScreen)),
      );
      expect(container.read(selectedLanguageProvider), 'am');
    });
  });
}

class _DelayedSettingsRepository extends InMemorySettingsRepository {
  final List<Completer<void>> completers = [];
  final List<ListingFilter> savedFilters = [];

  @override
  Future<void> saveLastFilter(ListingFilter filter) async {
    final completer = Completer<void>();
    completers.add(completer);
    await completer.future;
    savedFilters.add(filter);
    await super.saveLastFilter(filter);
  }
}
