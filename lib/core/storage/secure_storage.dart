/// Almacenamiento seguro de tokens y preferencias locales.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/token_model.dart';

class SecureStorage {
  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kTheme = 'theme_mode'; // 'light', 'dark', 'system'

  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  Future<void> saveTokens(TokenModel tokens) async {
    await _secure.write(key: _kAccessToken, value: tokens.accessToken);
    await _secure.write(key: _kRefreshToken, value: tokens.refreshToken);
  }

  Future<TokenModel?> loadTokens() async {
    final access = await _secure.read(key: _kAccessToken);
    final refresh = await _secure.read(key: _kRefreshToken);
    if (access == null || refresh == null) return null;
    return TokenModel(
      accessToken: access,
      refreshToken: refresh,
      expiresIn: 0,
      user: UserModel(
        id: '',
        email: '',
        displayName: '',
        role: '',
        timezone: '',
      ),
    );
  }

  Future<void> clearTokens() async {
    await _secure.delete(key: _kAccessToken);
    await _secure.delete(key: _kRefreshToken);
  }

  Future<String?> readAccessToken() => _secure.read(key: _kAccessToken);

  Future<String?> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kTheme);
  }

  Future<void> saveTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTheme, theme);
  }
}
