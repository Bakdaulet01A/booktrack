import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/api/session.dart';
import 'core/app/booktrack_app.dart';
import 'core/env.dart';
import 'core/links/link_opener.dart';
import 'core/storage/file_cache.dart';
import 'core/storage/photo_store.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/catalogue/book_repository.dart';
import 'features/catalogue/caching_book_repository.dart';
import 'features/catalogue/fake_book_repository.dart';
import 'features/catalogue/http_book_repository.dart';
import 'features/library/entry_repository.dart';
import 'features/library/fake_entry_repository.dart';
import 'features/library/http_entry_repository.dart';
import 'features/library/library_model.dart';
import 'features/profile/device_photo_source.dart';
import 'features/profile/photo_source.dart';
import 'features/profile/settings_model.dart';

typedef _Repositories = ({
  BookRepository books,
  EntryRepository entries,
  AuthRepository auth,
});

/// The only place that chooses implementations (R19).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = SecureStore();
  final session = Session();
  final repositories = Env.useFakes
      ? _fakes()
      : _real(store: store, session: session);
  final auth = AuthModel(repositories.auth, store);
  final signedIn = await auth.hasSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: prefs),
        Provider<BookRepository>.value(value: repositories.books),
        Provider<EntryRepository>.value(value: repositories.entries),
        Provider<AuthRepository>.value(value: repositories.auth),
        Provider<PhotoSource>.value(value: DevicePhotoSource()),
        Provider<PhotoStore>.value(value: const PhotoStore()),
        Provider<LinkOpener>.value(value: const BrowserLinkOpener()),
        ChangeNotifierProvider.value(value: session),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => SettingsModel(prefs)),
        ChangeNotifierProvider(
          create: (_) => LibraryModel(repositories.entries),
        ),
      ],
      child: BookTrackApp(signedIn: signedIn),
    ),
  );
}

/// Deterministic, offline (F11).
_Repositories _fakes() {
  const delay = Duration(milliseconds: 400);
  return (
    books: FakeBookRepository(delay: delay),
    entries: FakeEntryRepository(delay: delay),
    auth: FakeAuthRepository(delay: delay),
  );
}

/// One ApiClient per host. Only the DummyJSON client reads the token, so
/// Open Library and MockAPI never receive it.
_Repositories _real({required SecureStore store, required Session session}) {
  final catalogue = ApiClient.network(
    host: Env.catalogueHost,
    // Open Library asks clients to identify themselves.
    headers: const {'User-Agent': 'BookTrack/0.2 (Flutter course project)'},
    onUnauthorized: session.expire,
  );
  final library = ApiClient.network(
    host: Env.host,
    onUnauthorized: session.expire,
  );
  final authClient = ApiClient.network(
    host: Env.authHost,
    store: store,
    onUnauthorized: session.expire,
  );
  return (
    books: CachingBookRepository(
      HttpBookRepository(catalogue),
      FileCache(getApplicationDocumentsDirectory),
    ),
    entries: HttpEntryRepository(library, basePath: Env.basePath),
    auth: HttpAuthRepository(authClient),
  );
}
