/// Implementación del repository de cursos.
import '../../domain/entities/course_entity.dart';
import '../../domain/repositories/course_repository.dart';
import '../datasources/course_remote_datasource.dart';

class CourseRepositoryImpl implements CourseRepository {
  final CourseRemoteDataSource remote;
  CourseRepositoryImpl({required this.remote});

  @override
  Future<List<CourseEntity>> getPublishedCourses() async {
    final data = await remote.getCourses();
    return data.map((e) => CourseEntity(
      id: e['id'] as String,
      title: e['title'] as String,
      description: e['description'] as String,
      status: e['status'] as String,
    )).toList();
  }

  @override
  Future<void> enroll(String courseId) async {
    await remote.enroll(courseId);
  }
}
