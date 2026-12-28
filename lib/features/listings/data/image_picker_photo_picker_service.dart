import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart'
    as permission_handler;

import '../domain/photo_picker_service.dart';
import '../domain/picked_photo.dart';

class ImagePickerPhotoPickerService implements PhotoPickerService {
  ImagePickerPhotoPickerService({
    ImagePicker? picker,
    Future<Directory> Function()? documentsDirectoryProvider,
    Future<permission_handler.PermissionStatus> Function()?
    requestCameraPermission,
    Future<XFile?> Function(ImageSource)? pickImage,
    Future<bool> Function()? openSettings,
  }) : _picker = picker ?? ImagePicker(),
       _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory,
       _requestCameraPermission =
           requestCameraPermission ??
           (() => permission_handler.Permission.camera.request()),
       _pickImageOverride = pickImage,
       _openSettings = openSettings ?? permission_handler.openAppSettings;

  final ImagePicker _picker;
  final Future<Directory> Function() _documentsDirectoryProvider;

  final Future<permission_handler.PermissionStatus> Function()
  _requestCameraPermission;

  final Future<XFile?> Function(ImageSource)? _pickImageOverride;
  final Future<bool> Function() _openSettings;

  @override
  Future<PhotoPickerResult> pickFromCamera() async {
    try {
      final permission = await _requestCameraPermission();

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
    return _pickImage(ImageSource.gallery);
  }

  Future<PhotoPickerResult> _pickImage(ImageSource source) async {
    try {
      final pickedFile = _pickImageOverride != null
          ? await _pickImageOverride(source)
          : await _picker.pickImage(source: source, requestFullMetadata: false);

      if (pickedFile == null) {
        return const PhotoPickerResult.cancelled();
      }

      final savedFile = await _saveToAppDirectory(pickedFile);

      return PhotoPickerResult.selected(
        PickedPhoto(path: savedFile.path, name: p.basename(savedFile.path)),
      );
    } on PlatformException catch (error) {
      return PhotoPickerResult.error(error.message ?? error.code);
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
    return _openSettings();
  }
}
