/// Represents a photo selected from the device.
///
/// The path points to the local image file.
class PickedPhoto {
  const PickedPhoto({
    required this.path,
    required this.name,
  });

  final String path;
  final String name;
}

/// Describes what happened when the user tried to select a photo.
enum PhotoPickerStatus {
  selected,
  cancelled,
  permissionDenied,
  permanentlyDenied,
  error,
}

/// Result returned by the photo picker service.
class PhotoPickerResult {
  const PhotoPickerResult._({
    required this.status,
    this.photo,
    this.errorMessage,
  });

  final PhotoPickerStatus status;
  final PickedPhoto? photo;
  final String? errorMessage;

  const PhotoPickerResult.selected(PickedPhoto photo)
      : this._(
          status: PhotoPickerStatus.selected,
          photo: photo,
        );

  const PhotoPickerResult.cancelled()
      : this._(status: PhotoPickerStatus.cancelled);

  const PhotoPickerResult.permissionDenied()
      : this._(status: PhotoPickerStatus.permissionDenied);

  const PhotoPickerResult.permanentlyDenied()
      : this._(status: PhotoPickerStatus.permanentlyDenied);

  const PhotoPickerResult.error(String message)
      : this._(
          status: PhotoPickerStatus.error,
          errorMessage: message,
        );
}
