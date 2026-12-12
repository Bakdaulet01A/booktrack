import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/features/auth/auth_model.dart';
import 'package:booktrack/features/auth/fake_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/storage/memory_secure_store.dart';

void main() {
  late MemorySecureStore store;
  late AuthModel model;

  setUp(() {
    store = MemorySecureStore();
    model = AuthModel(FakeAuthRepository(), store);
  });

  test('a successful login stores the token and the user', () async {
    final ok = await model.login('emilys', 'emilyspass');

    expect(ok, isTrue);
    expect(store.token, FakeAuthRepository.token);
    expect(model.user?.username, 'emilys');
    expect(await model.hasSession(), isTrue);
  });

  test('wrong credentials keep the server message and store nothing', () async {
    final ok = await model.login('emilys', 'wrong');

    expect(ok, isFalse);
    expect(store.token, isNull);
    expect(
      model.error,
      isA<ClientErrorException>().having(
        (e) => e.message,
        'message',
        'Invalid credentials',
      ),
    );
  });

  test('sign out clears the token', () async {
    await model.login('emilys', 'emilyspass');

    await model.signOut();

    expect(store.token, isNull);
    expect(model.user, isNull);
    expect(await model.hasSession(), isFalse);
  });

  test('a second login while one is in flight is ignored', () async {
    final slow = AuthModel(
      FakeAuthRepository(delay: const Duration(milliseconds: 20)),
      store,
    );

    final first = slow.login('emilys', 'emilyspass');
    final second = await slow.login('emilys', 'emilyspass');

    expect(second, isFalse);
    expect(await first, isTrue);
  });
}
