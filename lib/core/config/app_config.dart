/// Configuración de la app QuackCode mobile.
/// Las URLs se inyectan vía --dart-define en producción y nunca incluyen DATABASE_URL.
class AppConfig {
  static String get authBaseUrl =>
      const String.fromEnvironment('AUTH_BASE_URL', defaultValue: 'http://10.0.2.2:3001');
  static String get learningBaseUrl =>
      const String.fromEnvironment('LEARNING_BASE_URL', defaultValue: 'http://10.0.2.2:3002');

  // timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);
}
