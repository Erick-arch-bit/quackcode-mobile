/// Datasource remoto de cursos.
import '../../../../core/clients/learning_client.dart';

class CourseRemoteDataSource {
  final LearningClient client;
  CourseRemoteDataSource({required this.client});

  Future<List<dynamic>> getCourses() async {
    return client.getCourses() as Future<List<dynamic>>;
  }

  Future<Map<String, dynamic>> enroll(String courseId) async {
    return client.enrollCourse(courseId: courseId);
  }
}
