import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:booktrack/core/api/api_client.dart';
import 'package:booktrack/core/api/api_exception.dart';

import '../storage/memory_secure_store.dart';

import 'package:booktrack/core/api/parse.dart';

void main() {
  ApiClient clientFor(MockClientHandler handler, {MemorySecureStore? store}) =>
      ApiClient(MockClient(handler), host: 'example.com', store: store);

  test('404 becomes NotFoundException', () {
    final api = clientFor((_) async => http.Response('{}', 404));
    expect(api.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException with the status', () {
    final api = clientFor((_) async => http.Response('oops', 500));
    expect(
      api.get('/x'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });

  test('SocketException becomes NoConnectionException', () {
    final api = clientFor((_) async => throw const SocketException('offline'));
    expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('400 keeps the server message', () {
    final api = clientFor(
      (_) async => http.Response('{"message":"Invalid credentials"}', 400),
    );
    expect(
      api.post('/auth/login', {'u': 'a'}),
      throwsA(
        isA<ClientErrorException>().having(
          (e) => e.message,
          'message',
          'Invalid credentials',
        ),
      ),
    );
  });

  test('invalid JSON becomes BadResponseException', () {
    final api = clientFor((_) async => http.Response('<html>', 200));
    expect(api.get('/x'), throwsA(isA<BadResponseException>()));
  });

  test('an unexpected success status is rejected', () {
    final api = clientFor((_) async => http.Response('{}', 200));
    expect(
      api.post('/trips', {'a': 1}, expected: const {201}),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('adds the Bearer token from secure storage', () async {
    final store = MemorySecureStore()..token = 'abc';
    http.Request? sent;
    final api = clientFor((request) async {
      sent = request;
      return http.Response('[]', 200);
    }, store: store);

    await api.get('/trips');

    expect(sent?.headers['Authorization'], 'Bearer abc');
    expect(sent?.url.scheme, 'https');
  });

  test('sends no Authorization header without a store', () async {
    http.Request? sent;
    final api = clientFor((request) async {
      sent = request;
      return http.Response('[]', 200);
    });

    await api.get('/countries');

    expect(sent?.headers.containsKey('Authorization'), isFalse);
  });

  test('extra headers are sent with every request', () async {
    late http.BaseRequest seen;
    final api = ApiClient(
      MockClient((request) async {
        seen = request;
        return http.Response('{}', 200);
      }),
      host: 'example.com',
      headers: const {'User-Agent': 'BookTrack/test'},
    );

    await api.get('/x');

    expect(seen.headers['User-Agent'], 'BookTrack/test');
  });

  test('401 calls onUnauthorized, then throws', () async {
    var calls = 0;
    final api = ApiClient(
      MockClient((_) async => http.Response('{"message":"x"}', 401)),
      host: 'example.com',
      onUnauthorized: () => calls++,
    );

    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(calls, 1);
  }, tags: 'exam');

  test('no answer within the timeout is NoConnectionException', () {
    final api = ApiClient(
      MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      }),
      host: 'example.com',
      timeout: const Duration(milliseconds: 20),
    );

    expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  group('parseBody', () {
    test('a FormatException becomes BadResponseException with the field', () {
      expect(
        () => parseBody('entries', () => throw const FormatException('title')),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            'entries: title',
          ),
        ),
      );
    });

    test(
      'a TypeError (wrong JSON type in a cast) becomes BadResponseException',
      () {
        final Object json = DateTime(2026);
        expect(
          () => parseBody('work', () => json as String),
          throwsA(
            isA<BadResponseException>().having(
              (e) => e.detail,
              'detail',
              startsWith('work: unexpected shape'),
            ),
          ),
        );
      },
      tags: 'exam',
    );

    test('asObject / asObjectList reject other shapes', () {
      expect(() => asObject([1]), throwsFormatException);
      expect(() => asObjectList({'a': 1}), throwsFormatException);
      expect(asObjectList([<String, dynamic>{}]), hasLength(1));
    });
  });
}
