import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/authentication/presentation/providers/authentication_providers.dart';
import '../../../listings/domain/listing.dart';
import '../../../listings/presentation/providers/listing_data_providers.dart';
import '../../data/in_memory_favorites_repository.dart';
import '../../domain/favorite.dart';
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

    return ref.read(favoritesRepositoryProvider).listByUser(user.id);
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
