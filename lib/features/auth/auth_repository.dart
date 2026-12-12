import 'auth_user.dart';

/// DummyJSON auth. Throws only ApiException subclasses.
abstract interface class AuthRepository {
  /// `POST /auth/login`. The token goes to secure storage, never to a model.
  Future<({String token, AuthUser user})> login(
    String username,
    String password,
  );

  /// `GET /auth/me` with the stored token; 401 when it is missing or expired.
  Future<AuthUser> me();
}
