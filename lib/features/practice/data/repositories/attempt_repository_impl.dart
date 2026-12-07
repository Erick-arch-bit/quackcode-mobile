/// Implementación del repository de intentos.
import '../../domain/entities/attempt_entity.dart';
import '../../domain/entities/answer_result.dart';
import '../../domain/entities/finish_result.dart';
import '../../domain/repositories/attempt_repository.dart';
import '../datasources/attempt_remote_datasource.dart';

class AttemptRepositoryImpl implements AttemptRepository {
  final AttemptRemoteDataSource remote;
  AttemptRepositoryImpl({required this.remote});

  @override
  Future<AttemptEntity> startAttempt(String lessonId,
      {String mode = 'lesson'}) async {
    final data = await remote.startAttempt(lessonId: lessonId, mode: mode);
    final qs = (data['questions'] as List<dynamic>?)
            ?.map((q) => {
                  'id': _requiredString(q, 'id', 'pregunta'),
                  'type': _requiredString(q, 'type', 'pregunta'),
                  'prompt': q['prompt'] as String?,
                  'code': q['code'] as String?,
                  'payload': q['payload'] as Map<String, dynamic>?,
                })
            .toList() ??
        [];
    return AttemptEntity(
      id: _requiredString(data, 'attempt_id', 'intento'),
      lessonId: lessonId,
      mode: data['mode'] as String? ?? mode,
      // POST /attempts creates or resumes only active attempts. Older
      // deployments may omit status, so keep the practice flow usable.
      status: _stringOrNull(data, 'status') ?? 'active',
      lives: data['lives'] as int? ?? 5,
      questions: qs.cast<Map<String, dynamic>>(),
    );
  }

  @override
  Future<AnswerResult> answerQuestion(
    String attemptId,
    String questionId,
    dynamic response,
  ) async {
    final data = await remote.answerQuestion(
      attemptId: attemptId,
      questionId: questionId,
      response: response,
    );
    return AnswerResult(
      correct: data['correct'] as bool,
      correctResponse: data['correct_response'],
      explanation: data['explanation'] as String? ?? '',
      lives: _asInt(data['lives'], fallback: 5),
      answeredCount: _asInt(data['answered_count']),
      attemptStatus: data['status'] as String? ??
          data['attempt_status'] as String? ??
          'active',
    );
  }

  @override
  Future<FinishResult> finishAttempt(String attemptId) async {
    final data = await remote.finishAttempt(attemptId);
    return FinishResult(
      status: _requiredString(data, 'status', 'resultado del intento'),
      score: data['score'] as int?,
      xpAwarded: data['xp_awarded'] as int? ?? 0,
      lives: data['lives'] as int? ?? 5,
      unlockedLessonId: data['unlocked_lesson_id'] as String?,
    );
  }

  @override
  Future<void> abandonAttempt(String attemptId) async {
    await remote.abandonAttempt(attemptId);
  }

  int _asInt(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  String? _stringOrNull(dynamic source, String key) {
    if (source is Map && source[key] is String) {
      return source[key] as String;
    }
    return null;
  }

  String _requiredString(dynamic source, String key, String objectName) {
    if (source is Map && source[key] is String) {
      return source[key] as String;
    }
    throw FormatException(
      'La respuesta de Learning API no incluye el campo "$key" en $objectName.',
    );
  }
}
