/// Domain entity de usuario.
class UserEntity {
  final String id;
  final String email;
  final String displayName;
  final String role;
  final String timezone;

  UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.timezone,
  });
}
