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
                  'id': q['id'] as String,
                  'type': q['type'] as String,
                  'prompt': q['prompt'] as String?,
                  'code': q['code'] as String?,
                  'payload': q['payload'] as Map<String, dynamic>?,
                })
            .toList() ??
        [];
    return AttemptEntity(
      id: data['attempt_id'] as String,
      lessonId: lessonId,
      mode: data['mode'] as String? ?? mode,
      status: data['status'] as String,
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
      lives: data['lives'] as int? ?? 5,
      answeredCount: data['answered_count'] as int? ?? 0,
    );
  }

  @override
  Future<FinishResult> finishAttempt(String attemptId) async {
    final data = await remote.finishAttempt(attemptId);
    return FinishResult(
      status: data['status'] as String,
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
}
