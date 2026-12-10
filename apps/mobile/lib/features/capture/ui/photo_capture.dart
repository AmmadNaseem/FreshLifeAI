import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../data/photo_picker_service.dart';

/// Gets a photo from the in-app live camera or from the gallery.
Future<XFile?> capturePhoto(
  BuildContext context,
  WidgetRef ref,
  ImageSource source,
) => source == ImageSource.camera
    ? context.push<XFile>(Routes.camera)
    : ref.read(photoPickerServiceProvider).pickFromGallery();
