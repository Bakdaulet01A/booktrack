import 'package:booktrack/features/profile/photo_source.dart';

/// Returns [next] for every pick; counts opened settings.
class FakePhotoSource implements PhotoSource {
  PhotoResult next = const PhotoCancelled();
  int settingsOpened = 0;

  @override
  Future<PhotoResult> pick(PhotoOrigin origin) async => next;

  @override
  Future<void> openSettings() async => settingsOpened++;
}
