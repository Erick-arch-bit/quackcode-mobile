/// Cliente Dio para Learning API.
import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';

class LearningClient {
  final Dio _dio;

  LearningClient({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.baseUrl = AppConfig.learningBaseUrl;
    _dio.options.connectTimeout = AppConfig.connectTimeout;
    _dio.options.receiveTimeout = AppConfig.receiveTimeout;
    _dio.options.sendTimeout = AppConfig.sendTimeout;
    _dio.options.headers['Content-Type'] = 'application/json; charset=utf-8';
    _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  Dio get dio => _dio;

  /// Añadir token de acceso a los headers
  void setAccessToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAccessToken() {
    _dio.options.headers.remove('Authorization');
  }

  // --- Catálogo ---
  Future<Map<String, dynamic>> getCourses({int limit = 20, String? cursor}) async {
    final res = await _dio.get('/courses', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return res.data as Map<String, dynamic>;
  }

  /// Inscripción a un curso
  Future<Map<String, dynamic>> enrollCourse({required String courseId}) async {
    final res = await _dio.post('/courses/$courseId/enroll');
    return res.data as Map<String, dynamic>;
  }

  /// Unidades y lecciones de un curso con estado
  Future<List<dynamic>> getUnits({required String courseId}) async {
    final res = await _dio.get('/courses/$courseId/units');
    return res.data as List<dynamic>;
  }

  /// Lección por id (teoría, sin respuestas)
  Future<Map<String, dynamic>> getLesson({required String lessonId}) async {
    final res = await _dio.get('/lessons/$lessonId');
    return res.data as Map<String, dynamic>;
  }

  // --- Intentos ---
  Future<Map<String, dynamic>> startAttempt({
    required String lessonId,
    String mode = 'lesson',
  }) async {
    final res = await _dio.post('/attempts', data: {
      'lesson_id': lessonId,
      'mode': mode,
    });
    return res.data as Map<String, dynamic>;
  }

  /// Responder una pregunta
  Future<Map<String, dynamic>> answerQuestion({
    required String attemptId,
    required String questionId,
    required dynamic response,
  }) async {
    final res = await _dio.post(
      '/attempts/$attemptId/answers',
      data: {'question_id': questionId, 'response': response},
    );
    return res.data as Map<String, dynamic>;
  }

  /// Finalizar intento
  Future<Map<String, dynamic>> finishAttempt({required String attemptId}) async {
    final res = await _dio.post('/attempts/$attemptId/finish');
    return res.data as Map<String, dynamic>;
  }

  /// Abandonar intento
  Future<void> abandonAttempt({required String attemptId}) async {
    await _dio.post('/attempts/$attemptId/abandon');
  }

  // --- Progreso y stats ---
  Future<Map<String, dynamic>> getProgress({String? courseId}) async {
    final res = await _dio.get('/progress', queryParameters: {
      if (courseId != null) 'course_id': courseId,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getStats() async {
    final res = await _dio.get('/stats');
    return res.data as Map<String, dynamic>;
  }

  // --- Repaso ---
  Future<Map<String, dynamic>> getReview({int limit = 20, String? cursor}) async {
    final res = await _dio.get('/review', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return res.data as Map<String, dynamic>;
  }

  // --- Notas CRUD ---
  Future<List<dynamic>> getNotes({int limit = 20, String? cursor}) async {
    final res = await _dio.get('/notes', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return res.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> createNote({
    required String title,
    required String body,
  }) async {
    final res = await _dio.post('/notes', data: {'title': title, 'body': body});
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getNote({required String noteId}) async {
    final res = await _dio.get('/notes/$noteId');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateNote({
    required String noteId,
    String? title,
    String? body,
  }) async {
    final res = await _dio.patch(
      '/notes/$noteId',
      data: {
        if (title != null) 'title': title,
        if (body != null) 'body': body,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<void> deleteNote({required String noteId}) async {
    await _dio.delete('/notes/$noteId');
  }

  // --- Biblioteca conceptos ---
  Future<List<dynamic>> getConcepts({
    String? courseId,
    String? q,
    int limit = 20,
    String? cursor,
  }) async {
    final res = await _dio.get('/concepts', queryParameters: {
      if (courseId != null) 'course_id': courseId,
      if (q != null) 'q': q,
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return res.data as List<dynamic>;
  }

  // --- Logros ---
  Future<List<dynamic>> getAchievements() async {
    final res = await _dio.get('/achievements');
    return res.data as List<dynamic>;
  }

  // --- Admin ---
  Future<Map<String, dynamic>> adminPublishCourse({required String courseId}) async {
    final res = await _dio.post('/admin/courses/$courseId/publish');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> adminArchiveCourse({required String courseId}) async {
    final res = await _dio.post('/admin/courses/$courseId/archive');
    return res.data as Map<String, dynamic>;
  }
}
