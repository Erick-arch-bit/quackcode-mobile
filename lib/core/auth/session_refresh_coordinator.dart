import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/token_model.dart';
import '../storage/secure_storage.dart';

/// Shares a single rotating refresh request across both API clients.
class SessionRefreshCoordinator {
  SessionRefreshCoordinator._();

  static final _storage = SecureStorage();
  static Future<TokenModel?>? _refreshing;

  static Future<TokenModel?> refreshAfter401(String failedAccessToken) async {
    final saved = await _storage.loadTokens();
    if (saved == null || saved.refreshToken.isEmpty) return null;

    // Another request may already have rotated and stored the tokens.
    if (saved.accessToken != failedAccessToken) return saved;

    final activeRefresh = _refreshing;
    if (activeRefresh != null) return activeRefresh;

    final refresh = _refresh(saved.refreshToken);
    _refreshing = refresh;
    try {
      return await refresh;
    } finally {
      if (identical(_refreshing, refresh)) _refreshing = null;
    }
  }

  static Future<TokenModel?> _refresh(String refreshToken) async {
    try {
      final response = await Dio(BaseOptions(
        baseUrl: '${AppConfig.authBaseUrl}/v1',
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.sendTimeout,
        headers: const {'Content-Type': 'application/json; charset=utf-8'},
      )).post('/auth/refresh', data: {'refresh_token': refreshToken});
      final tokens = TokenModel.fromJson(response.data as Map<String, dynamic>);
      await _storage.saveTokens(tokens);
      return tokens;
    } catch (_) {
      await _storage.clearTokens();
      return null;
    }
  }
}
