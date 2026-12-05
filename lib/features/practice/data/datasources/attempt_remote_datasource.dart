/// Datasource remoto de intentos.
import '../../../../core/clients/learning_client.dart';

class AttemptRemoteDataSource {
  final LearningClient client;
  AttemptRemoteDataSource({required this.client});

  Future<Map<String, dynamic>> startAttempt({
    required String lessonId,
    String mode = 'lesson',
  }) async {
    return client.startAttempt(lessonId: lessonId, mode: mode);
  }

  Future<Map<String, dynamic>> answerQuestion({
    required String attemptId,
    required String questionId,
    required dynamic response,
  }) async {
    return client.answerQuestion(
      attemptId: attemptId,
      questionId: questionId,
      response: response,
    );
  }

  Future<Map<String, dynamic>> finishAttempt(String attemptId) async {
    return client.finishAttempt(attemptId: attemptId);
  }

  Future<void> abandonAttempt(String attemptId) async {
    return client.abandonAttempt(attemptId: attemptId);
  }
}
