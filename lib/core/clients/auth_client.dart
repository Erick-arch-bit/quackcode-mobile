/// Cliente Dio para Auth API.
import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';

class AuthClient {
  final Dio _dio;

  AuthClient({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.baseUrl = AppConfig.authBaseUrl;
    _dio.options.connectTimeout = AppConfig.connectTimeout;
    _dio.options.receiveTimeout = AppConfig.receiveTimeout;
    _dio.options.sendTimeout = AppConfig.sendTimeout;
    _dio.options.headers['Content-Type'] = 'application/json; charset=utf-8';
    _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  Dio get dio => _dio;

  /// Registro de usuario
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String displayName,
    String? timezone,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'display_name': displayName,
      if (timezone != null) 'timezone': timezone,
    });
    return res.data as Map<String, dynamic>;
  }

  /// Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return res.data as Map<String, dynamic>;
  }

  /// Refresh rotatorio
  Future<Map<String, dynamic>> refresh({required String refreshToken}) async {
    final res = await _dio.post('/auth/refresh', data: {
      'refresh_token': refreshToken,
    });
    return res.data as Map<String, dynamic>;
  }

  /// Logout (revoca familia)
  Future<void> logout({required String refreshToken}) async {
    await _dio.post('/auth/logout', data: {
      'refresh_token': refreshToken,
    });
  }

  /// Perfil del usuario autenticado
  Future<Map<String, dynamic>> getProfile({required String accessToken}) async {
    final res = await _dio.get(
      '/users/me',
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return res.data as Map<String, dynamic>;
  }

  /// Actualizar perfil
  Future<Map<String, dynamic>> patchProfile({
    required String accessToken,
    String? displayName,
    String? timezone,
  }) async {
    final res = await _dio.patch(
      '/users/me',
      data: {
        if (displayName != null) 'display_name': displayName,
        if (timezone != null) 'timezone': timezone,
      },
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
    return res.data as Map<String, dynamic>;
  }
}
