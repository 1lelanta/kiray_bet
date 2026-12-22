import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/favorites/data/in_memory_favorites_repository.dart';
import 'package:kiray_bet/features/favorites/data/synced_favorites_repository.dart';
import 'package:kiray_bet/features/favorites/domain/favorite.dart';
import 'package:kiray_bet/features/favorites/domain/favorites_remote_data_source.dart';
import 'package:kiray_bet/features/favorites/presentation/providers/favorites_providers.dart';

class _FakeRemote implements FavoritesRemoteDataSource {
  _FakeRemote(this.stored, {this.offline = false});

  final List<Favorite> stored;
  final bool offline;

  @override
  Future<List<Favorite>> fetch(String userId) async {
    if (offline) throw Exception('network unreachable');
    return stored.where((f) => f.userId == userId).toList();
  }

  @override
  Future<void> put(Favorite favorite) async {
    if (offline) throw Exception('network unreachable');
    stored.add(favorite);
  }

  @override
  Future<void> delete({
    required String userId,
    required String listingId,
  }) async {
    if (offline) throw Exception('network unreachable');
    stored.removeWhere((f) => f.userId == userId && f.listingId == listingId);
  }
}

Future<ProviderContainer> _launch(_FakeRemote remote) async {
  final container = ProviderContainer(
    overrides: [
      favoritesRepositoryProvider.overrideWith(
        (ref) => SyncedFavoritesRepository(
          local: InMemoryFavoritesRepository(),
          remote: remote,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);

  await container.read(currentUserProvider.future);
  await container
      .read(currentUserProvider.notifier)
      .signIn(email: 'tenant@kiray.demo', password: 'Demo1234');

  // Keep the favourites alive while the background sync runs.
  container.listen(favoritesProvider, (_, _) {});

  return container;
}

void main() {
  test('favourites from the server appear after the background sync', () async {
    final remote = _FakeRemote([
      Favorite(
        userId: DemoIds.tenant,
        listingId: 'yeka-01',
        createdAt: DateTime.utc(2026, 12, 1),
      ),
    ]);
    final container = await _launch(remote);

    // The device copy (empty) is shown at once.
    expect(await container.read(favoritesProvider.future), isEmpty);

    // Let the background sync finish.
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(
      container.read(favoritesProvider).value?.map((f) => f.listingId),
      ['yeka-01'],
    );
  });

  test('an unreachable server leaves the device favourites alone', () async {
    final container = await _launch(_FakeRemote([], offline: true));

    expect(await container.read(favoritesProvider.future), isEmpty);

    await Future<void>.delayed(Duration.zero);

    expect(container.read(favoritesProvider).hasError, isFalse);
    expect(container.read(favoritesProvider).value, isEmpty);
  });
}
