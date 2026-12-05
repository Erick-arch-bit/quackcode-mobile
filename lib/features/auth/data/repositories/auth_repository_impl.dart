/// Implementación del repository de auth.
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/models/token_model.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  final SecureStorage storage;

  AuthRepositoryImpl({required this.remote, required this.storage});

  @override
  Future<UserEntity> login({required String email, required String password}) async {
    final tokens = await remote.login(email: email, password: password);
    await storage.saveTokens(tokens);
    return _toEntity(tokens.user);
  }

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
    required String displayName,
    String? timezone,
  }) async {
    final tokens = await remote.register(
      email: email,
      password: password,
      displayName: displayName,
      timezone: timezone,
    );
    await storage.saveTokens(tokens);
    return _toEntity(tokens.user);
  }

  @override
  Future<void> logout() async {
    final tokens = await storage.loadTokens();
    if (tokens != null) {
      await remote.logout(refreshToken: tokens.refreshToken);
    }
    await storage.clearTokens();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final tokens = await storage.loadTokens();
    if (tokens == null) return null;
    return _toEntity(tokens.user);
  }

  @override
  Future<bool> isAuthenticated() async {
    final tokens = await storage.loadTokens();
    return tokens != null && tokens.accessToken.isNotEmpty;
  }

  UserEntity _toEntity(UserModel m) => UserEntity(
    id: m.id,
    email: m.email,
    displayName: m.displayName,
    role: m.role,
    timezone: m.timezone,
  );
}
