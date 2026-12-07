import 'package:dio/dio.dart';

/// Converts the documented API error envelope into text suitable for the UI.
String apiErrorMessage(Object error) {
  if (error is! DioException) return error.toString();

  final data = error.response?.data;
  if (data is Map) {
    final envelope = data['error'];
    if (envelope is Map && envelope['message'] is String) {
      final message = envelope['message'] as String;
      final fields = envelope['fields'];
      if (fields is Map && fields.isNotEmpty) {
        final fieldMessages = fields.values.whereType<String>().join(' ');
        return fieldMessages.isEmpty ? message : '$message $fieldMessages';
      }
      final requestId = data['request_id'];
      if ((error.response?.statusCode ?? 0) >= 500 && requestId is String) {
        return '$message (referencia: $requestId)';
      }
      return message;
    }
    if (data['message'] is String) return data['message'] as String;
  }

  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'La solicitud tardó demasiado. Inténtalo de nuevo.',
    DioExceptionType.connectionError =>
      'No se pudo conectar con el servidor. Revisa tu conexión.',
    _ =>
      'No se pudo completar la solicitud${error.response?.statusCode == null ? '' : ' (HTTP ${error.response!.statusCode})'}.',
  };
}
