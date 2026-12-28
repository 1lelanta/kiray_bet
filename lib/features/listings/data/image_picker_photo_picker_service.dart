import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart'
    as permission_handler;

import '../domain/photo_picker_service.dart';
import '../domain/picked_photo.dart';

/// Real device implementation of PhotoPickerService.
///
/// Uses image_picker for camera/gallery selection and
/// permission_handler for camera permission management.
class ImagePickerPhotoPickerService implements PhotoPickerService {
  ImagePickerPhotoPickerService({
    ImagePicker? picker,
    Future<Directory> Function()? documentsDirectoryProvider,
  }) : _picker = picker ?? ImagePicker(),
       _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory;

  final ImagePicker _picker;
  final Future<Directory> Function() _documentsDirectoryProvider;

  @override
  Future<PhotoPickerResult> pickFromCamera() async {
    try {
      final permission =
          await permission_handler.Permission.camera.request();

      if (permission.isPermanentlyDenied || permission.isRestricted) {
        return const PhotoPickerResult.permanentlyDenied();
      }

      if (!permission.isGranted) {
        return const PhotoPickerResult.permissionDenied();
      }

      return await _pickImage(ImageSource.camera);
    } catch (error) {
      return PhotoPickerResult.error(error.toString());
    }
  }

  @override
  Future<PhotoPickerResult> pickFromGallery() async {
    return await _pickImage(ImageSource.gallery);
  }

  Future<PhotoPickerResult> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        requestFullMetadata: false,
      );

      if (pickedFile == null) {
        return const PhotoPickerResult.cancelled();
      }

      // Copy the selected image out of the temporary picker location.
      final savedFile = await _saveToAppDirectory(pickedFile);

      return PhotoPickerResult.selected(
        PickedPhoto(
          path: savedFile.path,
          name: p.basename(savedFile.path),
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

  Future<File> _saveToAppDirectory(XFile pickedFile) async {
    final appDirectory = await _documentsDirectoryProvider();

    final photosDirectory = Directory(
      p.join(appDirectory.path, 'listing_photos'),
    );

    await photosDirectory.create(recursive: true);

    final extension = p.extension(pickedFile.path);
    final safeExtension = extension.isEmpty ? '.jpg' : extension;

    final fileName =
        'listing_${DateTime.now().microsecondsSinceEpoch}$safeExtension';

    final destination = p.join(photosDirectory.path, fileName);

    return File(pickedFile.path).copy(destination);
  }

  @override
  Future<bool> openAppSettings() {
    return permission_handler.openAppSettings();
  }
}
