/// Datasource remoto de auth (llama al AuthClient de core).
import '../../../../core/clients/auth_client.dart';
import '../../../../core/models/token_model.dart';

class AuthRemoteDataSource {
  final AuthClient client;
  AuthRemoteDataSource({required this.client});

  Future<TokenModel> login({required String email, required String password}) async {
    final data = await client.login(email: email, password: password);
    return TokenModel.fromJson(data);
  }

  Future<TokenModel> register({
    required String email,
    required String password,
    required String displayName,
    String? timezone,
  }) async {
    final data = await client.register(
      email: email,
      password: password,
      displayName: displayName,
      timezone: timezone,
    );
    return TokenModel.fromJson(data);
  }

  Future<void> logout({required String refreshToken}) async {
    await client.logout(refreshToken: refreshToken);
  }

  Future<Map<String, dynamic>> getProfile({required String accessToken}) async {
    return client.getProfile(accessToken: accessToken);
  }
}
