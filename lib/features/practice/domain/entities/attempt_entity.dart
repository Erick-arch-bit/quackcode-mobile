/// Domain entity de intento de ejercicio.
class AttemptEntity {
  final String id;
  final String lessonId;
  final String mode;
  final String status;
  final int lives;
  final List<Map<String, dynamic>> questions;

  AttemptEntity({
    required this.id,
    required this.lessonId,
    required this.mode,
    required this.status,
    required this.lives,
    this.questions = const [],
  });

  AttemptEntity copyWith({int? lives}) => AttemptEntity(
        id: id,
        lessonId: lessonId,
        mode: mode,
        status: status,
        lives: lives ?? this.lives,
        questions: questions,
      );
}
