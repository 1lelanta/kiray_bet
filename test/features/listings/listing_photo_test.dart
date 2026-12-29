import 'dart:io';
import 'dart:convert';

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

  testWidgets('uses FileImage for a local photo path', (tester) async {
    late Directory directory;
    late File photoFile;

    await tester.runAsync(() async {
      directory = await Directory.systemTemp.createTemp();

      photoFile = File('${directory.path}/photo.png');

      // A valid 1x1 PNG image.
      const pngBase64 =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/pWQAAAAASUVORK5CYII=';

      await photoFile.writeAsBytes(base64Decode(pngBase64));
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListingPhoto(photoUrl: photoFile.path, width: 100, height: 100),
        ),
      ),
    );

    // Verify that the local image provider is FileImage.
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is FileImage,
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());

    await tester.runAsync(() async {
      await directory.delete(recursive: true);
    });
  });
  testWidgets('shows fallback when a local photo file is missing', (
    tester,
  ) async {
    late Directory directory;

    await tester.runAsync(() async {
      directory = await Directory.systemTemp.createTemp();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListingPhoto(
            photoUrl: '${directory.path}/missing.jpg',
            width: 100,
            height: 100,
          ),
        ),
      ),
    );

    // Allow the asynchronous file-loading error to be processed.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });

    await tester.pump();

    expect(find.byIcon(Icons.home_work_outlined), findsOneWidget);

    await tester.runAsync(() async {
      await directory.delete(recursive: true);
    });
  });
}
