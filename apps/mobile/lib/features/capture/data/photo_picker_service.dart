import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/client_config.dart';
import '../../../core/config/client_config_repository.dart';

final photoPickerServiceProvider = Provider<PhotoPickerService>(
  (ref) =>
      PhotoPickerService(ImagePicker(), () => ref.read(clientConfigProvider)),
);

/// Wraps the platform gallery picker with the app's photo settings.
class PhotoPickerService {
  PhotoPickerService(this._picker, this._config);
  final ImagePicker _picker;
  final ClientConfig Function() _config;

  Future<XFile?> pickFromGallery() {
    final config = _config();
    return _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: config.photoMaxWidth.toDouble(),
      imageQuality: config.photoQuality,
    );
  }

  /// A photo Android picked before the app was killed, if any.
  Future<XFile?> retrieveLostPhoto() async {
    final files = (await _picker.retrieveLostData()).files;
    return files == null || files.isEmpty ? null : files.first;
  }
}
