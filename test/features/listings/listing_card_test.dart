import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';

void main() {
  testWidgets(
    'displays listing information, photo fallback and trailing widget',
    (tester) async {
      final listing = demoListings.first;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListingCard(
              listing: listing,
              trailing: const Icon(Icons.favorite),
            ),
          ),
        ),
      );

      expect(find.text(listing.title), findsOneWidget);
      expect(
        find.text('${listing.subCity} · ${listing.neighbourhood}'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.home_work_outlined), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    },
  );
}
