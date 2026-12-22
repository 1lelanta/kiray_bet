import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../features/favorites/data/drift_favorites_repository.dart';
import '../../features/favorites/data/firestore_favorites_remote_data_source.dart';
import '../../features/favorites/data/synced_favorites_repository.dart';
import '../../features/favorites/presentation/providers/favorites_providers.dart';
import '../../features/listings/data/drift_listing_draft_repository.dart';
import '../../features/listings/presentation/providers/listing_draft_providers.dart';
import '../firebase/firebase_providers.dart';
import 'app_database.dart';

/// The app's single Drift database.
///
/// It is created in `bootstrap.dart` and supplied through
/// [databaseOverrides]; tests override it with an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'appDatabaseProvider must be overridden with databaseOverrides().',
  );
});

/// Provider overrides that connect the Drift database and its production
/// implementations. Used by `bootstrap.dart`.
List<Override> databaseOverrides(AppDatabase database) => [
  appDatabaseProvider.overrideWithValue(database),
  // Favourites are kept on the device and, with Firebase, mirrored to it.
  favoritesRepositoryProvider.overrideWith((ref) {
    final local = DriftFavoritesRepository(
      ref.watch(appDatabaseProvider).favoritesDao,
    );
    final firestore = ref.watch(firestoreProvider);
    if (firestore == null) return local;

    return SyncedFavoritesRepository(
      local: local,
      remote: FirestoreFavoritesRemoteDataSource(firestore),
    );
  }),
  listingDraftRepositoryProvider.overrideWith(
    (ref) => DriftListingDraftRepository(
      ref.watch(appDatabaseProvider).listingDraftsDao,
    ),
  ),
];
