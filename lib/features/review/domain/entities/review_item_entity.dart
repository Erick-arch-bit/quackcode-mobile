/// Domain entity de repaso.
class ReviewItemEntity {
  final String lessonId;
  final String lessonTitle;
  final String questionId;
  final String prompt;
  final DateTime missedAt;

  ReviewItemEntity({
    required this.lessonId,
    required this.lessonTitle,
    required this.questionId,
    required this.prompt,
    required this.missedAt,
  });
}
