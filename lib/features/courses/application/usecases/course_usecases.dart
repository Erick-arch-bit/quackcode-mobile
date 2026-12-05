/// Use cases de cursos.
import '../../domain/entities/course_entity.dart';
import '../../domain/repositories/course_repository.dart';

class GetCoursesUseCase {
  final CourseRepository repository;
  GetCoursesUseCase(this.repository);
  Future<List<CourseEntity>> call() => repository.getPublishedCourses();
}

class EnrollCourseUseCase {
  final CourseRepository repository;
  EnrollCourseUseCase(this.repository);
  Future<void> call(String courseId) => repository.enroll(courseId);
}
