/// Excepciones de la capa de datos.
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? fields;

  ApiException({
    required this.statusCode,
    required this.message,
    this.fields,
  });

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => 'AuthException: $message';
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
  @override
  String toString() => 'NetworkException: $message';
}
