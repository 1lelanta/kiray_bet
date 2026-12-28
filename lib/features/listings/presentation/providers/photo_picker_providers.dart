import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/image_picker_photo_picker_service.dart';
import '../../domain/photo_picker_service.dart';

/// Provides the device photo picker service.
///
/// Tests can override this provider with FakePhotoPickerService.
final photoPickerServiceProvider = Provider<PhotoPickerService>((ref) {
  return ImagePickerPhotoPickerService();
});
