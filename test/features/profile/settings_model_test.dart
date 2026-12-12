import 'package:booktrack/features/profile/settings_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to the system appearance', () async {
    SharedPreferences.setMockInitialValues({});
    final model = SettingsModel(await SharedPreferences.getInstance());

    expect(model.appearance, Appearance.system);
  });

  test('a changed appearance survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await SettingsModel(prefs).setAppearance(Appearance.dark);

    final restarted = SettingsModel(prefs);

    expect(restarted.appearance, Appearance.dark);
  });

  test('an unknown stored value falls back to system', () async {
    SharedPreferences.setMockInitialValues({'appearance': 'purple'});
    final model = SettingsModel(await SharedPreferences.getInstance());

    expect(model.appearance, Appearance.system);
  });
}
