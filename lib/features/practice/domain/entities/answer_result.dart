/// Resultado de responder una pregunta.
class AnswerResult {
  final bool correct;

  /// The API response may be a string, boolean, list, or object depending on
  /// the exercise type. Keep its JSON type intact for display/handling.
  final dynamic correctResponse;
  final String explanation;
  final int lives;
  final int answeredCount;
  final String attemptStatus;

  AnswerResult({
    required this.correct,
    required this.correctResponse,
    required this.explanation,
    required this.lives,
    required this.answeredCount,
    this.attemptStatus = 'active',
  });
}
