/// Implementación del repository de lecciones.
import '../../domain/entities/lesson_entity.dart';
import '../../domain/repositories/lesson_repository.dart';
import '../datasources/lesson_remote_datasource.dart';

class LessonRepositoryImpl implements LessonRepository {
  final LessonRemoteDataSource remote;
  LessonRepositoryImpl({required this.remote});

  @override
  Future<LessonEntity> getLesson(String lessonId) async {
    final data = await remote.getLesson(lessonId);
    return LessonEntity(
      id: data['id'] as String,
      title: data['title'] as String,
      theory: data['theory'] as String,
      questionCount: data['question_count'] as int,
    );
  }
}
