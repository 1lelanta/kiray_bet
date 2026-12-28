import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:kiray_bet/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listings_screen.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';

/// One "launch" of the app: a new container over the same on-device database.
Future<ProviderContainer> _launch(AppDatabase database) async {
  final container = ProviderContainer(
    overrides: databaseOverrides(database),
  );
  addTearDown(container.dispose);

  // The in-memory accounts are not saved, so the tenant signs in again. With
  // Firebase the session is restored by `restoreSession`.
  await container.read(currentUserProvider.future);
  await container
      .read(currentUserProvider.notifier)
      .signIn(email: 'tenant@kiray.demo', password: 'Demo1234');

  return container;
}

Widget _screen(ProviderContainer container, Widget screen) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: screen),
    );

void main() {
  testWidgets(
    'a favourite saved on Browse is still in Favourites after a restart',
    (tester) async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);

      // First launch: favourite the first listing on Browse.
      final firstLaunch = await _launch(database);
      await tester.pumpWidget(_screen(firstLaunch, const ListingsScreen()));
      await tester.pumpAndSettle();

      final favouritedId = tester
          .widget<ListingCard>(find.byType(ListingCard).first)
          .listing
          .id;

      await tester.tap(find.byType(FavoriteButton).first);
      await tester.pumpAndSettle();

      // Close the app.
      await tester.pumpWidget(const SizedBox.shrink());

      // Second launch: open Favourites.
      final secondLaunch = await _launch(database);
      await tester.pumpWidget(_screen(secondLaunch, const FavoritesScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ListingCard), findsOneWidget);
      expect(
        tester.widget<ListingCard>(find.byType(ListingCard)).listing.id,
        favouritedId,
      );
    },
  );

  testWidgets('removing a favourite is also remembered after a restart', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final firstLaunch = await _launch(database);
    await tester.pumpWidget(_screen(firstLaunch, const ListingsScreen()));
    await tester.pumpAndSettle();

    // Add, then remove again.
    await tester.tap(find.byType(FavoriteButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FavoriteButton).first);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());

    final secondLaunch = await _launch(database);
    await tester.pumpWidget(_screen(secondLaunch, const FavoritesScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(ListingCard), findsNothing);
  });
}
