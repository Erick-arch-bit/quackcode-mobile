/// Use case de lección.
import '../../domain/entities/lesson_entity.dart';
import '../../domain/repositories/lesson_repository.dart';

class GetLessonUseCase {
  final LessonRepository repository;
  GetLessonUseCase(this.repository);
  Future<LessonEntity> call(String lessonId) => repository.getLesson(lessonId);
}
