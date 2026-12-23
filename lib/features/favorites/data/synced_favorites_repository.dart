import 'package:flutter/foundation.dart';

import '../domain/favorite.dart';
import '../domain/favorites_remote_data_source.dart';
import '../domain/favorites_repository.dart';

/// Favourites on the device, mirrored to a server.
///
/// * Reads always come from the device, so favourites work offline.
/// * [add] and [remove] change the device first. The server is updated on a
///   best-effort basis: when it cannot be reached the change is kept on the
///   device and no error is raised.
/// * [sync] merges both sides: a favourite that exists on only one side is
///   copied to the other one. **Limit:** a favourite that was removed while the
///   server could not be reached comes back at the next sync, because the
///   repository does not remember pending removals.
class SyncedFavoritesRepository implements SyncableFavoritesRepository {
  factory SyncedFavoritesRepository({
    required FavoritesRepository local,
    required FavoritesRemoteDataSource remote,
  }) => SyncedFavoritesRepository._(local, remote);

  SyncedFavoritesRepository._(this._local, this._remote);

  final FavoritesRepository _local;
  final FavoritesRemoteDataSource _remote;

  @override
  Future<void> add(Favorite favorite) async {
    await _local.add(favorite);
    await _mirror(() => _remote.put(favorite));
  }

  @override
  Future<void> remove({
    required String userId,
    required String listingId,
  }) async {
    await _local.remove(userId: userId, listingId: listingId);
    await _mirror(() => _remote.delete(userId: userId, listingId: listingId));
  }

  @override
  Future<List<Favorite>> listByUser(String userId) => _local.listByUser(userId);

  @override
  Future<bool> isFavorite({
    required String userId,
    required String listingId,
  }) => _local.isFavorite(userId: userId, listingId: listingId);

  @override
  Future<void> sync(String userId) async {
    final remote = await _remote.fetch(userId);
    final local = await _local.listByUser(userId);

    final remoteIds = remote.map((favorite) => favorite.listingId).toSet();
    final localIds = local.map((favorite) => favorite.listingId).toSet();

    for (final favorite in remote) {
      if (!localIds.contains(favorite.listingId)) await _local.add(favorite);
    }

    for (final favorite in local) {
      if (!remoteIds.contains(favorite.listingId)) {
        await _remote.put(favorite);
      }
    }
  }

  Future<void> _mirror(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Could not update the favorites on the server: $error');
    }
  }
}
