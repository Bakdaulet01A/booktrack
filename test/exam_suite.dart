// Fast exam suite (F12). It holds no tests of its own: it runs the existing
// tests tagged 'exam' from these files in one isolate, so the files are
// compiled once. The name does not end in _test.dart, so a plain
// `flutter test` does not run these tests twice.
//
// Run: flutter test --no-pub --tags exam test/exam_suite.dart
import 'dart:io';

import 'core/api/api_client_test.dart' as api_client;
import 'core/env_test.dart' as env;
import 'features/auth/login_screen_test.dart' as login_screen;
import 'features/auth/session_expiry_test.dart' as session_expiry;
import 'features/catalogue/caching_book_repository_test.dart' as caching;
import 'features/catalogue/explore_screen_test.dart' as explore_screen;
import 'features/catalogue/search_model_test.dart' as search_model;
import 'features/late_answer_after_dispose_test.dart' as late_answer;
import 'features/library/library_entry_test.dart' as library_entry;
import 'features/library/library_model_test.dart' as library_model;
import 'features/library/my_library_screen_test.dart' as my_library_screen;
import 'features/library/progress_rules_test.dart' as progress_rules;
import 'features/library/reading_progress_screen_test.dart' as progress_screen;
import 'features/profile/profile_screen_test.dart' as profile_screen;

import 'package:flutter_test/flutter_test.dart';

/// Any real HTTP connection fails the suite: the exam tests run offline.
class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('the exam suite must not use the network');
}

void main() {
  setUpAll(() => HttpOverrides.global = _NoNetwork());
  group('api client', api_client.main);
  group('env', env.main);
  group('login screen', login_screen.main);
  group('session expiry', session_expiry.main);
  group('caching repository', caching.main);
  group('explore screen', explore_screen.main);
  group('search model', search_model.main);
  group('late answer', late_answer.main);
  group('library entry', library_entry.main);
  group('library model', library_model.main);
  group('my library screen', my_library_screen.main);
  group('progress rules', progress_rules.main);
  group('progress screen', progress_screen.main);
  group('profile screen', profile_screen.main);
}
