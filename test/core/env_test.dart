import 'dart:convert';
import 'dart:io';

import 'package:booktrack/core/env.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _envFile(String name) =>
    jsonDecode(File('env/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  group('build mode comes from the compiler constants', () {
    test('release, profile, debug labels', () {
      expect(Env.buildModeLabel(release: true, profile: false), 'release');
      expect(Env.buildModeLabel(release: false, profile: true), 'profile');
      expect(Env.buildModeLabel(release: false, profile: false), 'debug');
    });

    test('Env.buildMode follows kReleaseMode / kProfileMode', () {
      expect(
        Env.buildMode,
        Env.buildModeLabel(release: kReleaseMode, profile: kProfileMode),
      );
    });
  });

  group('environment', () {
    test('from an env file: just the name', () {
      expect(Env.environmentLabel(name: 'prod', fromFile: true), 'prod');
    });

    test('without an env file the default is marked', () {
      expect(
        Env.environmentLabel(name: 'local', fromFile: false),
        'local (no env file)',
      );
    });

    test('tests run without defines, so About would say so', () {
      expect(Env.hasEnvFile, isFalse);
      expect(Env.environment, 'local (no env file)');
    });
  });

  group('env files', () {
    final keys = RegExp(r"fromEnvironment\(\s*'([A-Z_]+)'")
        .allMatches(File('lib/core/env.dart').readAsStringSync())
        .map((m) => m.group(1));

    test('prod.json: ENV prod, real APIs, the default hosts', () {
      final prod = _envFile('prod');
      expect(prod['ENV'], 'prod');
      expect(prod['USE_FAKES'], false);
      expect(prod['API_HOST'], Env.host);
      expect(prod['API_BASE_PATH'], Env.basePath);
      expect(prod['CATALOGUE_HOST'], Env.catalogueHost);
      expect(prod['AUTH_HOST'], Env.authHost);
    });

    test('dev.json: ENV dev, fakes', () {
      final dev = _envFile('dev');
      expect(dev['ENV'], 'dev');
      expect(dev['USE_FAKES'], true);
    });

    test('every key in the env files is read by Env', () {
      for (final name in ['dev', 'prod']) {
        expect(keys, containsAll(_envFile(name).keys), reason: name);
      }
    });
  });

  group('android manifest', () {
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
      }, tags: 'exam');
    }
  });
}
