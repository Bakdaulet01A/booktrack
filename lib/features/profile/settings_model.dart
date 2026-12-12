import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../library/library_entry.dart';

/// Light, dark or follow the system. Mapped to ThemeMode in the app widget,
/// so this model does not import material.
enum Appearance { system, light, dark }

/// User settings kept in SharedPreferences (R20). Loaded before runApp.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs)
    : _appearance = Appearance.values.firstWhere(
        (mode) => mode.name == _prefs.getString(_appearanceKey),
        orElse: () => Appearance.system,
      ),
      _defaultShelf = _shelfFrom(_prefs.getString(_shelfKey));

  static const _appearanceKey = 'appearance';
  static const _shelfKey = 'default_shelf';

  final SharedPreferences _prefs;
  Appearance _appearance;
  ReadingStatus? _defaultShelf;

  Appearance get appearance => _appearance;

  /// The filter My Library opens with; null shows every book.
  ReadingStatus? get defaultShelf => _defaultShelf;

  Future<void> setAppearance(Appearance mode) async {
    if (mode == _appearance) return;
    _appearance = mode;
    notifyListeners();
    await _prefs.setString(_appearanceKey, mode.name);
  }

  Future<void> setDefaultShelf(ReadingStatus? shelf) async {
    if (shelf == _defaultShelf) return;
    _defaultShelf = shelf;
    notifyListeners();
    if (shelf == null) {
      await _prefs.remove(_shelfKey);
    } else {
      await _prefs.setString(_shelfKey, shelf.name);
    }
  }

  static ReadingStatus? _shelfFrom(String? name) {
    for (final status in ReadingStatus.values) {
      if (status.name == name) return status;
    }
    return null;
  }
}
