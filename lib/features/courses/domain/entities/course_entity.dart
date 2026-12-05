/// Feature de cursos: entidad de dominio.
class CourseEntity {
  final String id;
  final String title;
  final String description;
  final String status;

  CourseEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
  });
}
