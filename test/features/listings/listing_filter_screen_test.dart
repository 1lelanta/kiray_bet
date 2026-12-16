import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/domain/listing_filter.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_filter_screen.dart';

void main() {
  testWidgets('restores previously applied filter values', (tester) async {
    final container = ProviderContainer();

    addTearDown(container.dispose);

    container
        .read(listingFilterProvider.notifier)
        .update(
          const ListingFilter(
            subCity: 'Bole',
            minRent: 10000,
            maxRent: 30000,
            bedrooms: 2,
            sortOrder: ListingSortOrder.rentLowToHigh,
            amenities: ['Water'],
          ),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ListingFilterScreen()),
      ),
    );

    expect(find.text('10000'), findsOneWidget);
    expect(find.text('30000'), findsOneWidget);
    expect(find.text('Bole'), findsOneWidget);
    expect(find.text('2+'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
  });
}
