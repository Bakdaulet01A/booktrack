import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/photo_store.dart';
import '../auth/auth_repository.dart';
import '../auth/auth_user.dart';
import 'photo_source.dart';

/// The profile: the signed-in user from `/auth/me` and the photo, whose
/// file lives in the documents directory and whose path is in prefs (R32).
class ProfileModel extends ChangeNotifier {
  ProfileModel(this._auth, this._photos, this._store, this._prefs)
    : _photoPath = _prefs.getString(_photoKey);

  static const _photoKey = 'profile_photo_path';

  final AuthRepository _auth;
  final PhotoSource _photos;
  final PhotoStore _store;
  final SharedPreferences _prefs;

  AuthUser? _user;
  bool _loading = false;
  ApiException? _error;
  String? _photoPath;
  bool _changingPhoto = false;
  bool _disposed = false;

  AuthUser? get user => _user;
  bool get isLoading => _loading || _user == null && _error == null;
  ApiException? get error => _error;
  String? get photoPath => _photoPath;
  bool get isChangingPhoto => _changingPhoto;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      _user = await _auth.me();
    } on ApiException catch (error) {
      _error = error;
    }
    _loading = false;
    _notify();
  }

  /// Returns what happened, so the screen can explain a denial. Ignored
  /// (cancelled) while another pick is running.
  Future<PhotoResult> changePhoto(PhotoOrigin origin) async {
    if (_changingPhoto) return const PhotoCancelled();
    _changingPhoto = true;
    _notify();
    try {
      final result = await _photos.pick(origin);
      if (result is PhotoPicked) {
        final kept = await _store.keep(result.path);
        _photoPath = kept;
        await _prefs.setString(_photoKey, kept);
      }
      return result;
    } finally {
      _changingPhoto = false;
      _notify();
    }
  }

  Future<void> openSettings() => _photos.openSettings();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
