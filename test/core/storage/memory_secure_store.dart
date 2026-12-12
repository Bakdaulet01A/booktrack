import 'package:booktrack/core/storage/secure_store.dart';

/// SecureStore without the platform plugin, for tests.
class MemorySecureStore implements SecureStore {
  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> deleteToken() async => token = null;
}
