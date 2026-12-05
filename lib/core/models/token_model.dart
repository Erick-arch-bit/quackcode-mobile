/// Modelo de sesión de usuario (tokens y perfil).
class TokenModel {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserModel user;

  TokenModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  factory TokenModel.fromJson(Map<String, dynamic> json) {
    return TokenModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresIn: json['expires_in'] as int,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_in': expiresIn,
    'user': user.toJson(),
  };
}

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String role;
  final String timezone;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.timezone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String,
      role: json['role'] as String,
      timezone: json['timezone'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'display_name': displayName,
    'role': role,
    'timezone': timezone,
  };
}
