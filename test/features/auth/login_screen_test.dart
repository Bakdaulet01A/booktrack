import 'package:booktrack/features/auth/fake_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  Future<void> signIn(WidgetTester tester, String password) async {
    await tester.enterText(find.byType(TextFormField).first, 'emilys');
    await tester.enterText(find.byType(TextFormField).last, password);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
  }

  testWidgets('empty fields show messages beside the fields', (tester) async {
    await pumpBookTrack(tester, signedIn: false);

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('wrong password shows the server message, no token', (
    tester,
  ) async {
    final deps = await pumpBookTrack(tester, signedIn: false);

    await signIn(tester, 'wrong');

    expect(find.text('Invalid credentials'), findsOneWidget);
    expect(deps.store.token, isNull);
  });

  testWidgets('auth gate: login stores the token and opens the home tabs', (
    tester,
  ) async {
    final deps = await pumpBookTrack(tester, signedIn: false);

    await signIn(tester, 'emilyspass');

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(deps.store.token, FakeAuthRepository.token);
  }, tags: 'exam');

  testWidgets('auth gate: a stored session opens home; sign out asks', (
    tester,
  ) async {
    final deps = await pumpBookTrack(tester);
    expect(find.byType(NavigationBar), findsOneWidget);

    await openTab(tester, 'Profile');
    await tester.tap(find.widgetWithText(ListTile, 'Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    expect(deps.store.token, isNull);
  }, tags: 'exam');
}
