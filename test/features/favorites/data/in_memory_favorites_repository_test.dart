import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/favorites/data/in_memory_favorites_repository.dart';
import 'package:kiray_bet/features/favorites/domain/favorite.dart';

void main() {
  late InMemoryFavoritesRepository repository;

  setUp(() {
    repository = InMemoryFavoritesRepository();
  });

  test('adds and retrieves a favorite', () async {
    final favorite = Favorite(
      userId: 'tenant-1',
      listingId: 'listing-1',
      createdAt: DateTime(2026, 11, 26),
    );

    await repository.add(favorite);

    final result = await repository.listByUser('tenant-1');

    expect(result, hasLength(1));
    expect(result.first.listingId, 'listing-1');
  });

  test('does not add duplicate favorites', () async {
    final favorite = Favorite(
      userId: 'tenant-1',
      listingId: 'listing-1',
      createdAt: DateTime(2026, 11, 26),
    );

    await repository.add(favorite);
    await repository.add(favorite);

    final result = await repository.listByUser('tenant-1');

    expect(result, hasLength(1));
  });

  test('removes a favorite', () async {
    final favorite = Favorite(
      userId: 'tenant-1',
      listingId: 'listing-1',
      createdAt: DateTime(2026, 11, 26),
    );

    await repository.add(favorite);
    await repository.remove(
      userId: 'tenant-1',
      listingId: 'listing-1',
    );

    expect(
      await repository.isFavorite(
        userId: 'tenant-1',
        listingId: 'listing-1',
      ),
      false,
    );
  });

  test('keeps favorites separate between users', () async {
    await repository.add(
      Favorite(
        userId: 'tenant-1',
        listingId: 'listing-1',
        createdAt: DateTime(2026, 11, 26),
      ),
    );

    expect(
      await repository.listByUser('tenant-2'),
      isEmpty,
    );
  });

  test('checks whether a listing is a favorite', () async {
    await repository.add(
      Favorite(
        userId: 'tenant-1',
        listingId: 'listing-1',
        createdAt: DateTime(2026, 11, 26),
      ),
    );

    expect(
      await repository.isFavorite(
        userId: 'tenant-1',
        listingId: 'listing-1',
      ),
      true,
    );

    expect(
      await repository.isFavorite(
        userId: 'tenant-1',
        listingId: 'listing-2',
      ),
      false,
    );
  });
}
