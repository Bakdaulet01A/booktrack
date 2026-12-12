/// Where a new profile photo comes from.
enum PhotoOrigin { camera, gallery }

/// What happened when the user asked for a photo. Every permission outcome
/// has its own case, so the screen must handle each (R31).
sealed class PhotoResult {
  const PhotoResult();
}

class PhotoPicked extends PhotoResult {
  const PhotoPicked(this.path);

  /// A temporary file; the profile copies it to the documents directory.
  final String path;
}

/// The user closed the picker or the camera without a photo.
class PhotoCancelled extends PhotoResult {
  const PhotoCancelled();
}

/// Permission denied this time; asking again is allowed.
class PhotoDenied extends PhotoResult {
  const PhotoDenied();
}

/// Permanently denied or restricted; only the system settings can help.
class PhotoBlocked extends PhotoResult {
  const PhotoBlocked();
}

/// The device camera and gallery behind an interface, so tests run
/// without plugins.
abstract interface class PhotoSource {
  Future<PhotoResult> pick(PhotoOrigin origin);

  /// Opens the app's page in the system settings.
  Future<void> openSettings();
}
