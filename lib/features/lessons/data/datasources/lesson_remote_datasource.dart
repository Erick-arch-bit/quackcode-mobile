/// Datasource remoto de lecciones.
import '../../../../core/clients/learning_client.dart';

class LessonRemoteDataSource {
  final LearningClient client;
  LessonRemoteDataSource({required this.client});

  Future<Map<String, dynamic>> getLesson(String lessonId) async {
    return client.getLesson(lessonId: lessonId);
  }
}
