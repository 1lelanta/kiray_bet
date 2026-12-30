abstract interface class ListingPhotoRepository {
  /// Uploads a device-local image and returns a URL that other devices can
  /// display. Existing network URLs are preserved by callers.
  Future<String> upload({
    required String ownerId,
    required String listingId,
    required String filePath,
  });
}
