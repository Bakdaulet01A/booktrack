import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Release builds use only the main manifest; v1.0.0 was first built
/// without INTERNET and could not reach any API.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  for (final permission in ['INTERNET', 'CAMERA']) {
    test('main manifest declares $permission', () {
      expect(
        manifest,
        contains(
          '<uses-permission android:name="android.permission.$permission"',
        ),
      );
    });
  }
}
