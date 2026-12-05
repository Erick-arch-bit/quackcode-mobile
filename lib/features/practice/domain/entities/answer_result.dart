/// Resultado de responder una pregunta.
class AnswerResult {
  final bool correct;
  final String correctResponse;
  final String explanation;
  final int lives;
  final int answeredCount;

  AnswerResult({
    required this.correct,
    required this.correctResponse,
    required this.explanation,
    required this.lives,
    required this.answeredCount,
  });
}
