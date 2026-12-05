/// Resultado de finalizar intento.
class FinishResult {
  final String status;
  final int? score;
  final int xpAwarded;
  final int lives;
  final String? unlockedLessonId;

  FinishResult({
    required this.status,
    required this.score,
    required this.xpAwarded,
    required this.lives,
    this.unlockedLessonId,
  });
}
