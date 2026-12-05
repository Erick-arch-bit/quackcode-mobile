/// Repository de intentos (interfaz de dominio).
import '../entities/attempt_entity.dart';
import '../entities/answer_result.dart';
import '../entities/finish_result.dart';

abstract class AttemptRepository {
  Future<AttemptEntity> startAttempt(String lessonId, {String mode = 'lesson'});
  Future<AnswerResult> answerQuestion(String attemptId, String questionId, dynamic response);
  Future<FinishResult> finishAttempt(String attemptId);
  Future<void> abandonAttempt(String attemptId);
}
