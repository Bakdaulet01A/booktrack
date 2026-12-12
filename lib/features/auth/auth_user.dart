import '../../core/api/json_read.dart';

/// The signed-in user from DummyJSON. Carries no token (R9).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.image,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json.read<num>('id').toInt(),
    username: json.read<String>('username'),
    email: json.read<String>('email'),
    firstName: json.read<String>('firstName'),
    lastName: json.read<String>('lastName'),
    image: json.readOrNull<String>('image'),
  );

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? image;

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
    'image': image,
  };
}
