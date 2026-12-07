/// Cliente Dio para Learning API.
import 'package:dio/dio.dart';
import '../../core/config/app_config.dart';
import '../auth/session_refresh_coordinator.dart';
import '../storage/secure_storage.dart';

class LearningClient {
  final Dio _dio;

  LearningClient({Dio? dio, SecureStorage? storage}) : _dio = dio ?? Dio() {
    _dio.options.baseUrl = '${AppConfig.learningBaseUrl}/v1';
    _dio.options.connectTimeout = AppConfig.connectTimeout;
    _dio.options.receiveTimeout = AppConfig.receiveTimeout;
    _dio.options.sendTimeout = AppConfig.sendTimeout;
    _dio.options.headers['Content-Type'] = 'application/json; charset=utf-8';
    final secureStorage = storage ?? SecureStorage();
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final accessToken = await secureStorage.readAccessToken();
        if (accessToken != null && accessToken.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final options = error.requestOptions;
        final authorization = options.headers['Authorization'] as String?;
        final failedToken = authorization?.startsWith('Bearer ') == true
            ? authorization!.substring(7)
            : null;
        if (error.response?.statusCode != 401 ||
            failedToken == null ||
            options.extra['session_refresh_retried'] == true) {
          handler.next(error);
          return;
        }

        final tokens =
            await SessionRefreshCoordinator.refreshAfter401(failedToken);
        if (tokens == null) {
          handler.next(error);
          return;
        }

        options
          ..headers['Authorization'] = 'Bearer ${tokens.accessToken}'
          ..extra['session_refresh_retried'] = true;
        try {
          handler.resolve(await _dio.fetch<dynamic>(options));
        } on DioException catch (retryError) {
          handler.next(retryError);
        }
      },
    ));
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
  Future<List<dynamic>> getCourses({int limit = 20, String? cursor}) async {
    final res = await _dio.get('/courses', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return (res.data as Map<String, dynamic>)['items'] as List<dynamic>;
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
  Future<Map<String, dynamic>> finishAttempt(
      {required String attemptId}) async {
    final res = await _dio.post('/attempts/$attemptId/finish');
    return res.data as Map<String, dynamic>;
  }

  /// Abandonar intento
  Future<void> abandonAttempt({required String attemptId}) async {
    await _dio.post('/attempts/$attemptId/abandon');
  }

  // --- Progreso y stats ---
  /// Without courseId the contract returns a list; with it, a single course.
  Future<dynamic> getProgress({String? courseId}) async {
    final res = await _dio.get('/progress', queryParameters: {
      if (courseId != null) 'course_id': courseId,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> getStats() async {
    final res = await _dio.get('/stats');
    return res.data as Map<String, dynamic>;
  }

  // --- Repaso ---
  Future<Map<String, dynamic>> getReview(
      {int limit = 20, String? cursor}) async {
    final res = await _dio.get('/review', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return res.data as Map<String, dynamic>;
  }

  // --- Notas CRUD ---
  Future<List<dynamic>> getNotes({int limit = 50, String? cursor}) async {
    final res = await _dio.get('/notes', queryParameters: {
      'limit': limit,
      if (cursor != null) 'cursor': cursor,
    });
    return (res.data as Map<String, dynamic>)['items'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> createNote({
    required String title,
    required String body,
  }) async {
    final res = await _dio.post('/notes', data: {'title': title, 'body': body});
    final created = res.data as Map<String, dynamic>;
    return getNote(noteId: created['id'] as String);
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
    await _dio.patch(
      '/notes/$noteId',
      data: {
        if (title != null) 'title': title,
        if (body != null) 'body': body,
      },
    );
    return getNote(noteId: noteId);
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
    return (res.data as Map<String, dynamic>)['items'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> getConceptsPage({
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
    return res.data as Map<String, dynamic>;
  }

  // --- Logros ---
  Future<List<dynamic>> getAchievements() async {
    final res = await _dio.get('/achievements');
    return res.data as List<dynamic>;
  }

  // --- Admin ---
  Future<Map<String, dynamic>> adminPublishCourse(
      {required String courseId}) async {
    final res = await _dio.post('/admin/courses/$courseId/publish');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> adminArchiveCourse(
      {required String courseId}) async {
    final res = await _dio.post('/admin/courses/$courseId/archive');
    return res.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> adminList(String collection) async {
    final res = await _dio.get('/admin/$collection');
    return res.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> adminCreate(
    String collection,
    Map<String, dynamic> data,
  ) async {
    final res = await _dio.post('/admin/$collection', data: data);
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> adminUpdate(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    final res = await _dio.patch('/admin/$collection/$id', data: data);
    return res.data as Map<String, dynamic>;
  }

  Future<void> adminDelete(String collection, String id) async {
    await _dio.delete('/admin/$collection/$id');
  }
}
