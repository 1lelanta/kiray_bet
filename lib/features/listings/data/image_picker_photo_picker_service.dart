import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart'
    as permission_handler;

import '../domain/photo_picker_service.dart';
import '../domain/picked_photo.dart';

/// Real device implementation of PhotoPickerService.
///
/// Uses image_picker for camera/gallery selection and
/// permission_handler for camera permission management.
class ImagePickerPhotoPickerService implements PhotoPickerService {
  ImagePickerPhotoPickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PhotoPickerResult> pickFromCamera() async {
    // Camera access requires permission before opening the camera.
    final permission = await permission_handler.Permission.camera.request();

    if (permission.isPermanentlyDenied || permission.isRestricted) {
      return const PhotoPickerResult.permanentlyDenied();
    }

    if (!permission.isGranted) {
      return const PhotoPickerResult.permissionDenied();
    }

    return _pickImage(ImageSource.camera);
  }

  @override
  Future<PhotoPickerResult> pickFromGallery() async {
    // The system photo picker handles access to the selected image.
    // We do not request broad storage permission here.
    return _pickImage(ImageSource.gallery);
  }

  Future<PhotoPickerResult> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        requestFullMetadata: false,
      );

      // image_picker returns null when the user cancels.
      if (file == null) {
        return const PhotoPickerResult.cancelled();
      }

      return PhotoPickerResult.selected(
        PickedPhoto(
          path: file.path,
          name: file.name,
        ),
      );
    } on PlatformException catch (error) {
      return PhotoPickerResult.error(
        error.message ?? error.code,
      );
    } catch (error) {
      return PhotoPickerResult.error(error.toString());
    }
  }

  @override
  Future<bool> openAppSettings() {
    return permission_handler.openAppSettings();
  }
}
