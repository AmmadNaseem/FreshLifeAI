import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/app_config.dart';

final photoPickerServiceProvider = Provider<PhotoPickerService>(
  (ref) => PhotoPickerService(ImagePicker()),
);

/// Wraps the platform gallery picker with the app's photo settings.
class PhotoPickerService {
  PhotoPickerService(this._picker);
  final ImagePicker _picker;

  Future<XFile?> pickFromGallery() => _picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: AppConfig.photoMaxWidth.toDouble(),
    imageQuality: AppConfig.photoQuality,
  );

  /// A photo Android picked before the app was killed, if any.
  Future<XFile?> retrieveLostPhoto() async {
    final files = (await _picker.retrieveLostData()).files;
    return files == null || files.isEmpty ? null : files.first;
  }
}
