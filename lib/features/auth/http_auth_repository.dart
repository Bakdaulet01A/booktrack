import '../../core/api/api_client.dart';
import '../../core/api/json_read.dart';
import '../../core/api/parse.dart';
import 'auth_repository.dart';
import 'auth_user.dart';

/// DummyJSON auth. The client carries the stored token for `/auth/me`.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._client);

  final ApiClient _client;

  /// Token lifetime asked from DummyJSON; after it `/auth/me` is 401.
  static const tokenMinutes = 60;

  @override
  Future<({String token, AuthUser user})> login(
    String username,
    String password,
  ) async {
    final body = await _client.post(
      '/auth/login',
      {
        'username': username,
        'password': password,
        'expiresInMins': tokenMinutes,
      },
      expected: const {200},
    );
    return parseBody('login', () {
      final json = asObject(body);
      return (
        token: json.read<String>('accessToken'),
        user: AuthUser.fromJson(json),
      );
    });
  }

  @override
  Future<AuthUser> me() async {
    final body = await _client.get('/auth/me');
    return parseBody('me', () => AuthUser.fromJson(asObject(body)));
  }
}
