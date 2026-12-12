import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light, dark or follow the system. Mapped to ThemeMode in the app widget,
/// so this model does not import material.
enum Appearance { system, light, dark }

/// User settings kept in SharedPreferences (R20). Loaded before runApp.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs)
    : _appearance = Appearance.values.firstWhere(
        (mode) => mode.name == _prefs.getString(_appearanceKey),
        orElse: () => Appearance.system,
      );

  static const _appearanceKey = 'appearance';

  final SharedPreferences _prefs;
  Appearance _appearance;

  Appearance get appearance => _appearance;

  Future<void> setAppearance(Appearance mode) async {
    if (mode == _appearance) return;
    _appearance = mode;
    notifyListeners();
    await _prefs.setString(_appearanceKey, mode.name);
  }
}
