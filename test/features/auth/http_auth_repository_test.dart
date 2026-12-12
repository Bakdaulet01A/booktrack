import 'dart:convert';

import 'package:booktrack/core/api/api_client.dart';
import 'package:booktrack/core/api/api_exception.dart';
import 'package:booktrack/features/auth/http_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../core/storage/memory_secure_store.dart';

void main() {
  final user = {
    'id': 1,
    'username': 'emilys',
    'email': 'emily.johnson@x.dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'image': 'https://dummyjson.com/icon/emilys/128',
  };

  test('login posts the credentials and returns the token apart', () async {
    late http.Request seen;
    final repository = HttpAuthRepository(
      ApiClient(
        MockClient((request) async {
          seen = request;
          return http.Response(
            jsonEncode({...user, 'accessToken': 'abc', 'refreshToken': 'r'}),
            200,
          );
        }),
        host: 'dummyjson.com',
      ),
    );

    final result = await repository.login('emilys', 'emilyspass');

    expect(seen.url.path, '/auth/login');
    expect(jsonDecode(seen.body), {
      'username': 'emilys',
      'password': 'emilyspass',
      'expiresInMins': HttpAuthRepository.tokenMinutes,
    });
    expect(result.token, 'abc');
    expect(result.user.fullName, 'Emily Johnson');
  });

  test('wrong credentials keep the server message (400)', () {
    final repository = HttpAuthRepository(
      ApiClient(
        MockClient(
          (_) async => http.Response('{"message":"Invalid credentials"}', 400),
        ),
        host: 'dummyjson.com',
      ),
    );

    expect(
      repository.login('emilys', 'wrong'),
      throwsA(
        isA<ClientErrorException>().having(
          (e) => e.message,
          'message',
          'Invalid credentials',
        ),
      ),
    );
  });

  test('me sends the stored token; 401 expires the session', () async {
    final store = MemorySecureStore()..token = 'expired';
    String? sent;
    var expired = 0;
    final repository = HttpAuthRepository(
      ApiClient(
        MockClient((request) async {
          sent = request.headers['Authorization'];
          return http.Response('{"message":"Token Expired!"}', 401);
        }),
        host: 'dummyjson.com',
        store: store,
        onUnauthorized: () => expired++,
      ),
    );

    await expectLater(repository.me(), throwsA(isA<UnauthorizedException>()));
    expect(sent, 'Bearer expired');
    expect(expired, 1);
  });
}
