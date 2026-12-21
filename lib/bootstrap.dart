import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/database/database_providers.dart';
import 'features/onboarding/data/shared_preferences_onboarding_repository.dart';
import 'features/onboarding/presentation/providers/onboarding_providers.dart';
import 'features/profile/data/shared_preferences_settings_repository.dart';
import 'features/profile/presentation/providers/app_settings_provider.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final database = AppDatabase();

  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          SharedPreferencesSettingsRepository(prefs),
        ),
        onboardingRepositoryProvider.overrideWithValue(
          SharedPreferencesOnboardingRepository(prefs),
        ),
        ...databaseOverrides(database),
      ],
      child: const KirayBetApp(),
    ),
  );
}
