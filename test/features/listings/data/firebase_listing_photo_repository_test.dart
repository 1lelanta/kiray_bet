import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/firebase_listing_photo_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseStorage extends Mock implements FirebaseStorage {}

void main() {
  test(
    'reports a missing selected file before contacting Firebase Storage',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'listing-photo-repository-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final missingFile = File('${directory.path}/missing.jpg');
      final storage = _MockFirebaseStorage();
      final repository = FirebaseListingPhotoRepository(storage);

      await expectLater(
        repository.upload(
          ownerId: 'owner-1',
          listingId: 'listing-1',
          filePath: missingFile.path,
        ),
        throwsA(isA<FileSystemException>()),
      );
      verifyNever(() => storage.ref(any()));
    },
  );
}
