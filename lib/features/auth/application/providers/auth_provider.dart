/// Provider de sesión (gestión de estado de auth).
import 'package:flutter/foundation.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../core/clients/auth_client.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/datasources/auth_remote_datasource.dart';


class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  UserEntity? _user;
  bool _loading = false;
  String? _error;

  AuthProvider({
    required SecureStorage storage,
    required AuthClient client,
  })  : _repository = AuthRepositoryImpl(
          remote: AuthRemoteDataSource(client: client),
          storage: storage,
        );

  UserEntity? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> init() async {
    _loading = true;
    notifyListeners();
    try {
      _user = await _repository.getCurrentUser();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.login(email: email, password: password);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    String? timezone,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repository.register(
        email: email,
        password: password,
        displayName: displayName,
        timezone: timezone,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _loading = true;
    notifyListeners();
    await _repository.logout();
    _user = null;
    _loading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
