import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/fake_photo_picker_service.dart';
import 'package:kiray_bet/features/listings/domain/picked_photo.dart';

void main() {
  group('FakePhotoPickerService', () {
    const photo = PickedPhoto(
      path: '/test/house.jpg',
      name: 'house.jpg',
    );

    test('returns a selected photo from the camera', () async {
      final service = FakePhotoPickerService(
        cameraResults: [
          const PhotoPickerResult.selected(photo),
        ],
      );

      final result = await service.pickFromCamera();

      expect(result.status, PhotoPickerStatus.selected);
      expect(result.photo?.path, photo.path);
      expect(result.photo?.name, photo.name);
      expect(service.cameraCalls, 1);
    });

    test('returns a selected photo from the gallery', () async {
      final service = FakePhotoPickerService(
        galleryResults: [
          const PhotoPickerResult.selected(photo),
        ],
      );

      final result = await service.pickFromGallery();

      expect(result.status, PhotoPickerStatus.selected);
      expect(result.photo?.path, photo.path);
      expect(service.galleryCalls, 1);
    });

    test('returns cancellation when the camera queue is empty', () async {
      final service = FakePhotoPickerService();

      final result = await service.pickFromCamera();

      expect(result.status, PhotoPickerStatus.cancelled);
      expect(result.photo, isNull);
    });

    test('returns cancellation when the gallery queue is empty', () async {
      final service = FakePhotoPickerService();

      final result = await service.pickFromGallery();

      expect(result.status, PhotoPickerStatus.cancelled);
      expect(result.photo, isNull);
    });

    test('returns permission denied result', () async {
      final service = FakePhotoPickerService(
        cameraResults: [
          const PhotoPickerResult.permissionDenied(),
        ],
      );

      final result = await service.pickFromCamera();

      expect(result.status, PhotoPickerStatus.permissionDenied);
    });

    test('returns permanently denied result', () async {
      final service = FakePhotoPickerService(
        cameraResults: [
          const PhotoPickerResult.permanentlyDenied(),
        ],
      );

      final result = await service.pickFromCamera();

      expect(result.status, PhotoPickerStatus.permanentlyDenied);
    });

    test('returns picker errors', () async {
      final service = FakePhotoPickerService(
        galleryResults: [
          const PhotoPickerResult.error('Gallery unavailable'),
        ],
      );

      final result = await service.pickFromGallery();

      expect(result.status, PhotoPickerStatus.error);
      expect(result.errorMessage, 'Gallery unavailable');
    });

    test('opens app settings', () async {
      final service = FakePhotoPickerService();

      expect(service.settingsOpened, isFalse);

      final result = await service.openAppSettings();

      expect(result, isTrue);
      expect(service.settingsOpened, isTrue);
    });

    test('consumes queued results in order', () async {
      final service = FakePhotoPickerService(
        galleryResults: [
          const PhotoPickerResult.selected(photo),
          const PhotoPickerResult.cancelled(),
        ],
      );

      final first = await service.pickFromGallery();
      final second = await service.pickFromGallery();

      expect(first.status, PhotoPickerStatus.selected);
      expect(second.status, PhotoPickerStatus.cancelled);
      expect(service.galleryCalls, 2);
    });
  });
}
