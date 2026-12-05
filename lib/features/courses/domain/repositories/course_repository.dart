/// Repository de cursos (interfaz de dominio).
import '../entities/course_entity.dart';

abstract class CourseRepository {
  Future<List<CourseEntity>> getPublishedCourses();
  Future<void> enroll(String courseId);
}
