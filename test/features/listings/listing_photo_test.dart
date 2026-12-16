import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_photo.dart';

void main() {
  testWidgets('shows fallback when photo URL is null', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ListingPhoto(photoUrl: null, width: 100, height: 100),
        ),
      ),
    );

    expect(find.byIcon(Icons.home_work_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('shows fallback for an invalid photo URL', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ListingPhoto(
            photoUrl: 'placeholder://photo-1',
            width: 100,
            height: 100,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.home_work_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
