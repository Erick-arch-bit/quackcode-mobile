/// Use cases de auth (capa application).
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;
  LoginUseCase(this.repository);
  Future<UserEntity> call({required String email, required String password}) =>
      repository.login(email: email, password: password);
}

class RegisterUseCase {
  final AuthRepository repository;
  RegisterUseCase(this.repository);
  Future<UserEntity> call({
    required String email,
    required String password,
    required String displayName,
    String? timezone,
  }) =>
      repository.register(
        email: email,
        password: password,
        displayName: displayName,
        timezone: timezone,
      );
}

class LogoutUseCase {
  final AuthRepository repository;
  LogoutUseCase(this.repository);
  Future<void> call() => repository.logout();
}

class GetCurrentUserUseCase {
  final AuthRepository repository;
  GetCurrentUserUseCase(this.repository);
  Future<UserEntity?> call() => repository.getCurrentUser();
}

class IsAuthenticatedUseCase {
  final AuthRepository repository;
  IsAuthenticatedUseCase(this.repository);
  Future<bool> call() => repository.isAuthenticated();
}
