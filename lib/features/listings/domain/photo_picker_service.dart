import 'picked_photo.dart';

/// Defines the operations available for selecting listing photos.
///
/// Implementations can use device plugins, while the presentation
/// layer depends only on this interface.
abstract interface class PhotoPickerService {
  /// Opens the device camera.
  Future<PhotoPickerResult> pickFromCamera();

  /// Opens the device gallery/photo picker.
  Future<PhotoPickerResult> pickFromGallery();

  /// Opens the application's settings page.
  Future<bool> openAppSettings();
}
