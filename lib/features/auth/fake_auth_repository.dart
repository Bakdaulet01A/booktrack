import '../../core/api/api_exception.dart';
import 'auth_repository.dart';
import 'auth_user.dart';

/// Deterministic auth for tests and `USE_FAKES=true`. Accepts the public
/// DummyJSON demo account `emilys` / `emilyspass`.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = Duration.zero, this.failWith});

  static const username = 'emilys';
  static const password = 'emilyspass';
  static const token = 'fake-token';

  static const user = AuthUser(
    id: 1,
    username: username,
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
  );

  final Duration delay;

  /// When set, every call throws it.
  ApiException? failWith;

  @override
  Future<({String token, AuthUser user})> login(
    String username,
    String password,
  ) async {
    await _wait();
    if (username != FakeAuthRepository.username ||
        password != FakeAuthRepository.password) {
      throw const ClientErrorException(400, 'Invalid credentials');
    }
    return (token: token, user: user);
  }

  @override
  Future<AuthUser> me() async {
    await _wait();
    return user;
  }

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final failure = failWith;
    if (failure != null) throw failure;
  }
}
