import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';
import 'package:kiray_bet/core/firebase/firebase_providers.dart';
import 'package:kiray_bet/core/widgets/offline_banner.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/listing_seeder.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listings_screen.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';
import 'package:kiray_bet/core/localization/common_strings.dart';

import 'support/switchable_firestore.dart';

ProviderContainer _launch(SwitchableFirestore firestore, AppDatabase database) {
  final container = ProviderContainer(
    // A failed provider must show its error instead of retrying.
    retry: (_, _) => null,
    overrides: [
      firestoreProvider.overrideWithValue(firestore),
      appDatabaseProvider.overrideWithValue(database),
    ],
  );
  addTearDown(container.dispose);

  return container;
}

Widget _browse(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: const MaterialApp(home: ListingsScreen()),
);

void main() {
  testWidgets('Browse shows the saved listings when there is no connection', (
    tester,
  ) async {
    final firestore = SwitchableFirestore();
    await seedListingsIfEmpty(firestore, demoListings);

    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    // First launch, online: the listings are loaded and saved on the device.
    await tester.pumpWidget(_browse(_launch(firestore, database)));
    await tester.pumpAndSettle();

    expect(find.byType(ListingCard), findsWidgets);
    expect(find.byType(OfflineBanner), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());

    // Second launch, offline: the saved copy is shown with a banner.
    firestore.offline = true;

    await tester.pumpWidget(_browse(_launch(firestore, database)));
    await tester.pumpAndSettle();

    expect(find.byType(ListingCard), findsWidgets);
    expect(find.byType(OfflineBanner), findsOneWidget);
  });

  testWidgets('with nothing saved, offline Browse shows an error and retries', (
    tester,
  ) async {
    final firestore = SwitchableFirestore()..offline = true;

    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(_browse(_launch(firestore, database)));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.error), findsOneWidget);
    expect(find.byType(ListingCard), findsNothing);

    // The connection returns and the user taps "Try again".
    await seedListingsIfEmptyOnline(firestore);
    await tester.tap(find.text(CommonStrings.tryAgain));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.error), findsNothing);
    expect(find.byType(ListingCard), findsWidgets);
  });
}

/// Brings the connection back and puts the sample listings on the server.
Future<void> seedListingsIfEmptyOnline(SwitchableFirestore firestore) async {
  firestore.offline = false;
  await seedListingsIfEmpty(firestore, demoListings);
}
