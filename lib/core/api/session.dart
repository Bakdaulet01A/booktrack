import 'package:flutter/foundation.dart';

/// Tells the app that the server rejected the token (401). The app widget
/// listens and returns to the login screen (F3).
class Session extends ChangeNotifier {
  int _expirations = 0;

  /// How many times the session expired; for tests.
  int get expirations => _expirations;

  void expire() {
    _expirations++;
    notifyListeners();
  }
}
