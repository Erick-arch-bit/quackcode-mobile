/// Use cases de intentos.
import '../../domain/entities/attempt_entity.dart';
import '../../domain/entities/answer_result.dart';
import '../../domain/entities/finish_result.dart';
import '../../domain/repositories/attempt_repository.dart';

class StartAttemptUseCase {
  final AttemptRepository repository;
  StartAttemptUseCase(this.repository);
  Future<AttemptEntity> call(String lessonId, {String mode = 'lesson'}) =>
      repository.startAttempt(lessonId, mode: mode);
}

class AnswerQuestionUseCase {
  final AttemptRepository repository;
  AnswerQuestionUseCase(this.repository);
  Future<AnswerResult> call(String attemptId, String questionId, dynamic response) =>
      repository.answerQuestion(attemptId, questionId, response);
}

class FinishAttemptUseCase {
  final AttemptRepository repository;
  FinishAttemptUseCase(this.repository);
  Future<FinishResult> call(String attemptId) => repository.finishAttempt(attemptId);
}

class AbandonAttemptUseCase {
  final AttemptRepository repository;
  AbandonAttemptUseCase(this.repository);
  Future<void> call(String attemptId) => repository.abandonAttempt(attemptId);
}
