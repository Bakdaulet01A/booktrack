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

  static String get mode => useFakes ? 'fake' : 'real';

  static String get buildMode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }
}
