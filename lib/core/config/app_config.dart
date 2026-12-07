/// Configuración de la app QuackCode mobile.
/// Las URLs base se inyectan vía --dart-define; los clientes agregan /v1.
/// Nunca incluyen DATABASE_URL ni la ruta /v1.
class AppConfig {
  static String get authBaseUrl =>
      _normalizeBaseUrl(const String.fromEnvironment('AUTH_BASE_URL',
          defaultValue: 'http://10.0.2.2:3001'));
  static String get learningBaseUrl =>
      _normalizeBaseUrl(const String.fromEnvironment('LEARNING_BASE_URL',
          defaultValue: 'http://10.0.2.2:3002'));

  static String _normalizeBaseUrl(String value) => value
      .trim()
      .replaceFirst(RegExp(r'/+$'), '')
      .replaceFirst(RegExp(r'/v1$', caseSensitive: false), '');

  // timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);
}
