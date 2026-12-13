import 'package:booktrack/core/api/session.dart';
import 'package:booktrack/core/links/link_opener.dart';
import 'package:booktrack/core/app/booktrack_app.dart';
import 'package:booktrack/core/storage/photo_store.dart';
import 'package:booktrack/features/auth/auth_model.dart';
import 'package:booktrack/features/auth/auth_repository.dart';
import 'package:booktrack/features/auth/fake_auth_repository.dart';
import 'package:booktrack/features/catalogue/book_repository.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:booktrack/features/library/entry_repository.dart';
import 'package:booktrack/features/library/fake_entry_repository.dart';
import 'package:booktrack/features/library/library_model.dart';
import 'package:booktrack/features/profile/photo_source.dart';
import 'package:booktrack/features/profile/settings_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/memory_secure_store.dart';
import '../features/profile/fake_photo_source.dart';

class FakePhotoStore implements PhotoStore {
  @override
  Future<String> keep(String pickedPath) async => '/documents/kept.jpg';
}

/// Everything main.dart wires, with fakes and in-memory storage.
class TestDeps {
  TestDeps({
    FakeEntryRepository? entries,
    FakeBookRepository? books,
    AuthRepository? auth,
  }) : entries = entries ?? FakeEntryRepository(),
       books = books ?? FakeBookRepository(),
       auth = auth ?? FakeAuthRepository();

  final FakeEntryRepository entries;
  final FakeBookRepository books;

  /// Replaceable, so a test can use the Http repository with a MockClient.
  AuthRepository auth;
  final store = MemorySecureStore();
  final photos = FakePhotoSource();
  final session = Session();
  final links = FakeLinkOpener();
  late SharedPreferences prefs;
}

Future<TestDeps> pumpBookTrack(
  WidgetTester tester, {
  bool signedIn = true,
  TestDeps? deps,
  Size size = const Size(400, 800),
  double textScale = 1,
}) async {
  final d = deps ?? TestDeps();
  SharedPreferences.setMockInitialValues({});
  PackageInfo.setMockInitialValues(
    appName: 'BookTrack',
    packageName: 'com.bakdaulet.booktrack',
    version: '0.2.0',
    buildNumber: '2',
    buildSignature: '',
  );
  d.prefs = await SharedPreferences.getInstance();
  if (signedIn) d.store.token = FakeAuthRepository.token;
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MultiProvider(
        providers: [
          Provider<SharedPreferences>.value(value: d.prefs),
          Provider<BookRepository>.value(value: d.books),
          Provider<EntryRepository>.value(value: d.entries),
          Provider<AuthRepository>.value(value: d.auth),
          Provider<PhotoSource>.value(value: d.photos),
          Provider<PhotoStore>.value(value: FakePhotoStore()),
          Provider<LinkOpener>.value(value: d.links),
          ChangeNotifierProvider.value(value: d.session),
          ChangeNotifierProvider(create: (_) => AuthModel(d.auth, d.store)),
          ChangeNotifierProvider(create: (_) => SettingsModel(d.prefs)),
          ChangeNotifierProvider(create: (_) => LibraryModel(d.entries)),
        ],
        child: BookTrackApp(signedIn: signedIn),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return d;
}

/// Taps a bottom-navigation destination by its label.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Records the links instead of starting a browser.
class FakeLinkOpener implements LinkOpener {
  final opened = <Uri>[];

  /// What `open` answers; false simulates "no browser".
  bool succeeds = true;

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return succeeds;
  }
}
