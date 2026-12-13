import 'package:booktrack/core/api/api_client.dart';
import 'package:booktrack/features/auth/http_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('F3: a 401 from /auth/me clears the token and opens login', (
    tester,
  ) async {
    final deps = TestDeps();
    deps.auth = HttpAuthRepository(
      ApiClient(
        MockClient(
          (_) async => http.Response('{"message":"Token Expired!"}', 401),
        ),
        host: 'dummyjson.com',
        store: deps.store,
        onUnauthorized: deps.session.expire,
      ),
    );

    // The Profile tab asks /auth/me as soon as home opens.
    await pumpBookTrack(tester, deps: deps);

    expect(deps.session.expirations, 1);
    expect(deps.store.token, isNull);
    expect(find.text('Sign in'), findsOneWidget);
    expect(
      find.text('Your session has expired. Sign in again.'),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsNothing);
  }, tags: 'exam');
}
