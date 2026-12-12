import 'package:flutter/foundation.dart';

/// The only place that reads --dart-define values (R41).
abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  /// MockAPI host that stores the library entries.
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: '6b1af0e311ecea21e8b6c632.mockapi.io',
  );

  /// MockAPI path prefix.
  static const basePath = String.fromEnvironment(
    'API_BASE_PATH',
    defaultValue: '/api/v1',
  );

  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// Run on deterministic fake repositories, without the network.
  static const useFakes = bool.fromEnvironment('USE_FAKES');

  /// False when the app was built without `--dart-define-from-file`
  /// (for example a plain `flutter run`): then every value is a default.
  static const hasEnvFile = bool.hasEnvironment('ENV');

  static String get mode => useFakes ? 'fake' : 'real';

  /// The real Flutter build mode, from the compiler constants.
  static String get buildMode =>
      buildModeLabel(release: kReleaseMode, profile: kProfileMode);

  /// What About shows; says so when no env file was given.
  static String get environment =>
      environmentLabel(name: name, fromFile: hasEnvFile);

  @visibleForTesting
  static String buildModeLabel({required bool release, required bool profile}) {
    if (release) return 'release';
    if (profile) return 'profile';
    return 'debug';
  }

  @visibleForTesting
  static String environmentLabel({
    required String name,
    required bool fromFile,
  }) => fromFile ? name : '$name (no env file)';
}
