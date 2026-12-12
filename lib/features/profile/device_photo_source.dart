import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import 'photo_source.dart';

/// Camera through permission_handler + image_picker. The gallery uses the
/// system photo picker, which needs no runtime permission.
class DevicePhotoSource implements PhotoSource {
  DevicePhotoSource([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PhotoResult> pick(PhotoOrigin origin) async {
    if (origin == PhotoOrigin.camera) {
      // Asked at the moment of use, not at start-up.
      final status = await Permission.camera.request();
      switch (status) {
        case PermissionStatus.granted || PermissionStatus.limited:
          break;
        case PermissionStatus.denied:
          return const PhotoDenied();
        case PermissionStatus.permanentlyDenied ||
            PermissionStatus.restricted ||
            PermissionStatus.provisional:
          return const PhotoBlocked();
      }
    }
    final file = await _picker.pickImage(
      source: origin == PhotoOrigin.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    return file == null ? const PhotoCancelled() : PhotoPicked(file.path);
  }

  @override
  Future<void> openSettings() => openAppSettings();
}
