import '../domain/photo_picker_service.dart';
import '../domain/picked_photo.dart';

/// Fake implementation used to test photo selection without
/// opening the device camera or gallery.
class FakePhotoPickerService implements PhotoPickerService {
  FakePhotoPickerService({
    List<PhotoPickerResult>? cameraResults,
    List<PhotoPickerResult>? galleryResults,
    this.settingsOpened = false,
  }) : _cameraResults = [...(cameraResults ?? [])],
       _galleryResults = [...(galleryResults ?? [])];

  final List<PhotoPickerResult> _cameraResults;
  final List<PhotoPickerResult> _galleryResults;

  bool settingsOpened;

  int cameraCalls = 0;
  int galleryCalls = 0;

  @override
  Future<PhotoPickerResult> pickFromCamera() async {
    cameraCalls++;

    if (_cameraResults.isEmpty) {
      return const PhotoPickerResult.cancelled();
    }

    return _cameraResults.removeAt(0);
  }

  @override
  Future<PhotoPickerResult> pickFromGallery() async {
    galleryCalls++;

    if (_galleryResults.isEmpty) {
      return const PhotoPickerResult.cancelled();
    }

    return _galleryResults.removeAt(0);
  }

  @override
  Future<bool> openAppSettings() async {
    settingsOpened = true;
    return true;
  }
}
