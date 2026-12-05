/// Repository de lecciones (interfaz de dominio).
import '../entities/lesson_entity.dart';

abstract class LessonRepository {
  Future<LessonEntity> getLesson(String lessonId);
}
