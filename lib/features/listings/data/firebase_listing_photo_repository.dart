import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

import '../domain/listing_photo_repository.dart';

class FirebaseListingPhotoRepository implements ListingPhotoRepository {
  FirebaseListingPhotoRepository(this._storage);

  final FirebaseStorage _storage;

  @override
  Future<String> upload({
    required String ownerId,
    required String listingId,
    required String filePath,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('Selected listing photo is missing.', filePath);
    }
    final extension = p.extension(filePath).toLowerCase();
    final contentType = switch (extension) {
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      _ => 'image/jpeg',
    };
    final name = '${DateTime.now().microsecondsSinceEpoch}$extension';
    final reference = _storage.ref('listing_photos/$ownerId/$listingId/$name');
    await reference.putFile(file, SettableMetadata(contentType: contentType));
    return reference.getDownloadURL();
  }
}
