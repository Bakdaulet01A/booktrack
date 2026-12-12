import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';
import 'auth_user.dart';

/// Sign-in state. The token lives only in [SecureStore] (R9, R29).
class AuthModel extends ChangeNotifier {
  AuthModel(this._repository, this._store);

  final AuthRepository _repository;
  final SecureStore _store;

  AuthUser? _user;
  bool _busy = false;
  ApiException? _error;

  AuthUser? get user => _user;
  bool get isBusy => _busy;
  ApiException? get error => _error;

  /// True when a token was stored by an earlier session.
  Future<bool> hasSession() async => await _store.readToken() != null;

  /// Returns true when signed in. Ignored while a login is in flight.
  Future<bool> login(String username, String password) async {
    if (_busy) return false;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.login(username.trim(), password);
      await _store.saveToken(result.token);
      _user = result.user;
    } on ApiException catch (error) {
      _error = error;
    }
    _busy = false;
    notifyListeners();
    return _user != null;
  }

  Future<void> signOut() async {
    await _store.deleteToken();
    _user = null;
    _error = null;
    notifyListeners();
  }
}
