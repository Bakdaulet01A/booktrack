import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app/booktrack_app.dart';
import 'core/env.dart';
import 'core/storage/photo_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/catalogue/book_repository.dart';
import 'features/catalogue/fake_book_repository.dart';
import 'features/library/entry_repository.dart';
import 'features/library/fake_entry_repository.dart';
import 'features/library/library_model.dart';
import 'features/profile/device_photo_source.dart';
import 'features/profile/photo_source.dart';
import 'features/profile/settings_model.dart';

/// The only place that chooses implementations (R19).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = SecureStore();

  // Fake stage: the Http… repositories are wired here in Step 3 of
  // docs/plan.md, behind Env.useFakes.
  if (!Env.useFakes) {
    log('USE_FAKES is not set; real APIs are not wired yet.', name: 'main');
  }
  const delay = Duration(milliseconds: 400);
  final BookRepository books = FakeBookRepository(delay: delay);
  final EntryRepository entries = FakeEntryRepository(delay: delay);
  final AuthRepository authRepository = FakeAuthRepository(delay: delay);
  final auth = AuthModel(authRepository, store);
  final signedIn = await auth.hasSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: prefs),
        Provider<BookRepository>.value(value: books),
        Provider<EntryRepository>.value(value: entries),
        Provider<AuthRepository>.value(value: authRepository),
        Provider<PhotoSource>.value(value: DevicePhotoSource()),
        Provider<PhotoStore>.value(value: const PhotoStore()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => SettingsModel(prefs)),
        ChangeNotifierProvider(create: (_) => LibraryModel(entries)),
      ],
      child: BookTrackApp(signedIn: signedIn),
    ),
  );
}
