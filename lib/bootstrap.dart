import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/database/app_database.dart';
import 'core/database/database_providers.dart';
import 'core/firebase/firebase_providers.dart';
import 'core/firebase/firebase_setup.dart';
import 'features/authentication/data/firebase_authentication_repository.dart';
import 'features/authentication/presentation/providers/authentication_providers.dart';
import 'features/area_stats/data/http_area_stats_repository.dart';
import 'features/area_stats/presentation/providers/area_stats_providers.dart';
import 'features/listings/data/in_memory_listing_repository.dart';
import 'features/listings/data/firebase_listing_photo_repository.dart';
import 'features/listings/data/listing_seeder.dart';
import 'features/listings/presentation/providers/photo_picker_providers.dart';
import 'features/onboarding/data/shared_preferences_onboarding_repository.dart';
import 'features/onboarding/presentation/providers/onboarding_providers.dart';
import 'features/profile/data/shared_preferences_settings_repository.dart';
import 'features/profile/presentation/providers/app_settings_provider.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Resolve this before opening services so an unsafe production URL fails
  // immediately with a clear configuration error.
  final apiBaseUrl = AppConfig.apiBaseUrl;
  final prefs = await SharedPreferences.getInstance();
  final database = AppDatabase();

  // Without a Firebase configuration this is null and the app runs in memory.
  final firebase = await initializeFirebase();
  if (firebase != null && AppConfig.usesFirebaseEmulators) {
    debugPrint(
      'Using Firebase Auth emulator at '
      '${AppConfig.firebaseEmulatorHost}:${AppConfig.firebaseAuthEmulatorPort}',
    );
    firebase.auth.useAuthEmulator(
      AppConfig.firebaseEmulatorHost,
      AppConfig.firebaseAuthEmulatorPort,
    );
    firebase.firestore.useFirestoreEmulator(
      AppConfig.firebaseEmulatorHost,
      AppConfig.firebaseFirestoreEmulatorPort,
    );
    FirebaseStorage.instance.useStorageEmulator(
      AppConfig.firebaseEmulatorHost,
      9199,
    );
  }
  if (firebase != null && kDebugMode && AppConfig.seedFirestore) {
    try {
      final count = await seedListingsIfEmpty(
        firebase.firestore,
        demoListings,
        ownerId: AppConfig.seedOwnerId,
      );
      debugPrint('Seeded $count sample listings into Firestore.');
    } catch (error) {
      debugPrint('Could not seed Firestore: $error');
    }
  }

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
        if (firebase != null) ...[
          firestoreProvider.overrideWithValue(firebase.firestore),
          firebaseAuthProvider.overrideWithValue(firebase.auth),
          authenticationRepositoryProvider.overrideWithValue(
            FirebaseAuthenticationRepository(
              auth: firebase.auth,
              firestore: firebase.firestore,
            ),
          ),
          listingPhotoRepositoryProvider.overrideWithValue(
            FirebaseListingPhotoRepository(FirebaseStorage.instance),
          ),
        ],
        areaStatsRepositoryProvider.overrideWithValue(
          HttpAreaStatsRepository(
            client: http.Client(),
            baseUrl: apiBaseUrl,
            timeout: AppConfig.apiTimeout,
          ),
        ),
      ],
      child: const KirayBetApp(),
    ),
  );
}
