import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/domain/listing_filter.dart';
import 'package:kiray_bet/features/profile/data/shared_preferences_settings_repository.dart';
import 'package:kiray_bet/features/profile/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('saves and reloads settings, language, and the last filter', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = SharedPreferencesSettingsRepository(preferences);
    const settings = AppSettings(
      themePreference: AppThemePreference.dark,
      notificationsEnabled: false,
    );
    const filter = ListingFilter(
      subCity: 'Bole',
      minRent: 12000,
      bedrooms: 2,
      amenities: ['Parking'],
      sortOrder: ListingSortOrder.rentHighToLow,
    );

    await repository.save(settings);
    await repository.saveLanguage('am');
    await repository.saveLastFilter(filter);

    final restored = SharedPreferencesSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    expect(restored.load(), settings);
    expect(restored.loadLanguage(), 'am');
    expect(restored.loadLastFilter(), filter);
  });

  test(
    'recovers from a malformed persisted filter and unknown theme',
    () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesSettingsRepository.lastFilterKey: '{bad json',
        SharedPreferencesSettingsRepository.themePreferenceKey: 'future-theme',
      });
      final preferences = await SharedPreferences.getInstance();
      final repository = SharedPreferencesSettingsRepository(preferences);

      expect(repository.load(), const AppSettings());
      expect(repository.loadLastFilter(), const ListingFilter());
    },
  );
}
