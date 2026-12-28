import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/authentication/presentation/providers/authentication_providers.dart';
import '../../../listings/domain/listing.dart';
import '../../../listings/presentation/providers/listing_data_providers.dart';
import '../../data/in_memory_favorites_repository.dart';
import '../../domain/favorite.dart';
import '../../domain/favorites_remote_data_source.dart';
import '../../domain/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => InMemoryFavoritesRepository(),
);

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<Favorite>>(
  FavoritesNotifier.new,
);

class FavoritesNotifier extends AsyncNotifier<List<Favorite>> {
  @override
  Future<List<Favorite>> build() async {
    final user = ref.watch(currentUserProvider).value;

    if (user == null) return [];

    final repository = ref.read(favoritesRepositoryProvider);
    final local = await repository.listByUser(user.id);

    // Show the device copy at once and merge the server copy afterwards.
    if (repository is SyncableFavoritesRepository) {
      unawaited(_sync(repository, user.id, local.length));
    }

    return local;
  }

  Future<void> _sync(
    SyncableFavoritesRepository repository,
    String userId,
    int knownCount,
  ) async {
    try {
      await repository.sync(userId);
      final merged = await repository.listByUser(userId);
      if (ref.mounted && merged.length != knownCount) state = AsyncData(merged);
    } catch (_) {
      // Offline: keep the favourites on the device.
    }
  }

  Future<void> toggle(String listingId) async {
    final user = ref.read(currentUserProvider).value;

    if (user == null) return;

    final repository = ref.read(favoritesRepositoryProvider);

    try {
      final alreadyFavorite = await repository.isFavorite(
        userId: user.id,
        listingId: listingId,
      );

      if (alreadyFavorite) {
        await repository.remove(
          userId: user.id,
          listingId: listingId,
        );
      } else {
        await repository.add(
          Favorite(
            userId: user.id,
            listingId: listingId,
            createdAt: DateTime.now(),
          ),
        );
      }

      state = AsyncData(await repository.listByUser(user.id));
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> remove(String listingId) async {
    final user = ref.read(currentUserProvider).value;

    if (user == null) return;

    final repository = ref.read(favoritesRepositoryProvider);

    try {
      await repository.remove(
        userId: user.id,
        listingId: listingId,
      );

      state = AsyncData(await repository.listByUser(user.id));
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}

final favoriteListingsProvider = FutureProvider<List<Listing>>(
  (ref) async {
    final favorites = await ref.watch(favoritesProvider.future);
    final repository = ref.watch(listingRepositoryProvider);

    final listings = <Listing>[];

    for (final favorite in favorites) {
      final listing = await repository.getListingById(
        favorite.listingId,
      );

      if (listing != null) {
        listings.add(listing);
      }
    }

    return listings;
  },
);
