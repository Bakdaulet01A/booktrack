import 'package:booktrack/core/app/booktrack_app.dart';
import 'package:booktrack/features/auth/auth_model.dart';
import 'package:booktrack/features/auth/fake_auth_repository.dart';
import 'package:booktrack/features/catalogue/book_repository.dart';
import 'package:booktrack/features/catalogue/fake_book_repository.dart';
import 'package:booktrack/features/profile/settings_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/memory_secure_store.dart';

void main() {
  late MemorySecureStore store;

  Future<void> pumpApp(WidgetTester tester, {required bool signedIn}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<BookRepository>.value(value: FakeBookRepository()),
          ChangeNotifierProvider(
            create: (_) => AuthModel(FakeAuthRepository(), store),
          ),
          ChangeNotifierProvider(create: (_) => SettingsModel(prefs)),
        ],
        child: BookTrackApp(signedIn: signedIn),
      ),
    );
  }

  setUp(() => store = MemorySecureStore());

  testWidgets('empty fields show messages beside the fields', (tester) async {
    await pumpApp(tester, signedIn: false);

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('wrong password shows the server message, no token', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: false);

    await tester.enterText(find.byType(TextFormField).first, 'emilys');
    await tester.enterText(find.byType(TextFormField).last, 'wrong');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid credentials'), findsOneWidget);
    expect(store.token, isNull);
  });

  testWidgets('auth gate: login stores the token and opens Explore', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: false);

    await tester.enterText(find.byType(TextFormField).first, 'emilys');
    await tester.enterText(find.byType(TextFormField).last, 'emilyspass');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Explore'), findsOneWidget);
    expect(store.token, FakeAuthRepository.token);
  });

  testWidgets('auth gate: a stored session opens Explore; sign out asks', (
    tester,
  ) async {
    store.token = FakeAuthRepository.token;
    await pumpApp(tester, signedIn: true);
    expect(find.text('Explore'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    expect(store.token, isNull);
  });
}
