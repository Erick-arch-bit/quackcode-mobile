/// Domain entity de lección.
class LessonEntity {
  final String id;
  final String title;
  final String theory;
  final int questionCount;

  LessonEntity({
    required this.id,
    required this.title,
    required this.theory,
    required this.questionCount,
  });
}
