import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_detail_screen.dart';

void main() {
  testWidgets('details render a saved listing photo URL', (tester) async {
    final listing = demoListings.first.copyWith(
      photoUrls: const ['https://photos.test/owner/listing/photo.jpg'],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingByIdProvider.overrideWith((ref, id) async => listing),
        ],
        child: MaterialApp(home: ListingDetailScreen(listingId: listing.id)),
      ),
    );
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is NetworkImage &&
            (widget.image as NetworkImage).url ==
                'https://photos.test/owner/listing/photo.jpg',
      ),
      findsOneWidget,
    );
  });

  testWidgets('details show unavailable owner contact, never demo contact', (
    tester,
  ) async {
    final listing = demoListings.first;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingByIdProvider.overrideWith((ref, id) async => listing),
        ],
        child: MaterialApp(home: ListingDetailScreen(listingId: listing.id)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(ListingStrings.ownerUnavailable),
      200,
    );
    expect(find.text(ListingStrings.ownerUnavailable), findsOneWidget);
    expect(find.text(ListingStrings.demoOwnerName), findsNothing);
    expect(find.text(ListingStrings.demoOwnerPhone), findsNothing);
  });
}
