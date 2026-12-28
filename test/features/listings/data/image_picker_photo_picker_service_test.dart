import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kiray_bet/features/listings/data/image_picker_photo_picker_service.dart';
import 'package:kiray_bet/features/listings/domain/picked_photo.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  group('ImagePickerPhotoPickerService', () {
    late Directory tempDirectory;
    late Directory documentsDirectory;
    late File sourceImage;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'photo_picker_test_',
      );

      documentsDirectory = Directory('${tempDirectory.path}/documents');

      await documentsDirectory.create(recursive: true);

      sourceImage = File('${tempDirectory.path}/house.jpg');
      await sourceImage.writeAsBytes([1, 2, 3, 4]);
    });

    tearDown(() async {
      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('selects and saves a photo from the camera', () async {
      var pickerCalled = false;

      final service = ImagePickerPhotoPickerService(
        requestCameraPermission: () async => PermissionStatus.granted,
        pickImage: (source) async {
          pickerCalled = true;
          expect(source, ImageSource.camera);
          return XFile(sourceImage.path);
        },
        documentsDirectoryProvider: () async => documentsDirectory,
      );

      final result = await service.pickFromCamera();

      expect(result.status, PhotoPickerStatus.selected);
      expect(result.photo, isNotNull);
      expect(pickerCalled, isTrue);

      final savedFile = File(result.photo!.path);

      expect(await savedFile.exists(), isTrue);
      expect(await savedFile.readAsBytes(), [1, 2, 3, 4]);
      expect(result.photo!.name, savedFile.uri.pathSegments.last);
    });

    test('selects and saves a photo from the gallery', () async {
      var pickerCalled = false;

      final service = ImagePickerPhotoPickerService(
        pickImage: (source) async {
          pickerCalled = true;
          expect(source, ImageSource.gallery);
          return XFile(sourceImage.path);
        },
        documentsDirectoryProvider: () async => documentsDirectory,
      );

      final result = await service.pickFromGallery();

      expect(result.status, PhotoPickerStatus.selected);
      expect(result.photo, isNotNull);
      expect(pickerCalled, isTrue);
      expect(await File(result.photo!.path).exists(), isTrue);
    });

    test(
      'returns permission denied when camera permission is denied',
      () async {
        var pickerCalled = false;

        final service = ImagePickerPhotoPickerService(
          requestCameraPermission: () async => PermissionStatus.denied,
          pickImage: (_) async {
            pickerCalled = true;
            return XFile(sourceImage.path);
          },
        );

        final result = await service.pickFromCamera();

        expect(result.status, PhotoPickerStatus.permissionDenied);
        expect(pickerCalled, isFalse);
      },
    );

    test(
      'returns permanently denied when camera permission is permanently denied',
      () async {
        var pickerCalled = false;

        final service = ImagePickerPhotoPickerService(
          requestCameraPermission: () async =>
              PermissionStatus.permanentlyDenied,
          pickImage: (_) async {
            pickerCalled = true;
            return XFile(sourceImage.path);
          },
        );

        final result = await service.pickFromCamera();

        expect(result.status, PhotoPickerStatus.permanentlyDenied);
        expect(pickerCalled, isFalse);
      },
    );

    test(
      'returns permanently denied when camera permission is restricted',
      () async {
        final service = ImagePickerPhotoPickerService(
          requestCameraPermission: () async => PermissionStatus.restricted,
        );

        final result = await service.pickFromCamera();

        expect(result.status, PhotoPickerStatus.permanentlyDenied);
      },
    );

    test('returns cancelled when the user cancels the picker', () async {
      final service = ImagePickerPhotoPickerService(
        pickImage: (_) async => null,
      );

      final result = await service.pickFromGallery();

      expect(result.status, PhotoPickerStatus.cancelled);
      expect(result.photo, isNull);
    });

    test('returns an error when the picker throws PlatformException', () async {
      final service = ImagePickerPhotoPickerService(
        pickImage: (_) async {
          throw PlatformException(
            code: 'picker_failed',
            message: 'Camera unavailable',
          );
        },
      );

      final result = await service.pickFromGallery();

      expect(result.status, PhotoPickerStatus.error);
      expect(result.errorMessage, 'Camera unavailable');
    });

    test('returns an error when saving the selected photo fails', () async {
      final service = ImagePickerPhotoPickerService(
        pickImage: (_) async => XFile('${tempDirectory.path}/missing.jpg'),
        documentsDirectoryProvider: () async => documentsDirectory,
      );

      final result = await service.pickFromGallery();

      expect(result.status, PhotoPickerStatus.error);
      expect(result.errorMessage, isNotNull);
    });

    test('returns an error when requesting camera permission throws', () async {
      final service = ImagePickerPhotoPickerService(
        requestCameraPermission: () async {
          throw Exception('Permission request failed');
        },
      );

      final result = await service.pickFromCamera();

      expect(result.status, PhotoPickerStatus.error);
      expect(result.errorMessage, contains('Permission request failed'));
    });

    test('opens app settings using the injected operation', () async {
      var settingsOpened = false;

      final service = ImagePickerPhotoPickerService(
        openSettings: () async {
          settingsOpened = true;
          return true;
        },
      );

      final result = await service.openAppSettings();

      expect(result, isTrue);
      expect(settingsOpened, isTrue);
    });
  });
}
