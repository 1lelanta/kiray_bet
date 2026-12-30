import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/image_picker_photo_picker_service.dart';
import '../../domain/listing_photo_repository.dart';
import '../../domain/photo_picker_service.dart';

/// Provides the device photo picker service.
///
/// Tests can override this provider with FakePhotoPickerService.
final photoPickerServiceProvider = Provider<PhotoPickerService>((ref) {
  return ImagePickerPhotoPickerService();
});

/// Production bootstrap overrides this with Firebase Storage. Tests override
/// it with a fake so the form can verify upload success and failure behavior.
final listingPhotoRepositoryProvider = Provider<ListingPhotoRepository>((ref) {
  return _LocalListingPhotoRepository();
});

class _LocalListingPhotoRepository implements ListingPhotoRepository {
  @override
  Future<String> upload({
    required String ownerId,
    required String listingId,
    required String filePath,
  }) async => filePath;
}
