/// Práctica con selección previa, comprobación explícita y feedback del servidor.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clients/learning_client.dart';
import '../../application/providers/practice_provider.dart';
import '../../presentation/widgets/exercise_widgets.dart'
    show
        ExerciseAnswer,
        SingleAnswer,
        BooleanAnswer,
        ListAnswer,
        PairsAnswer,
        CodeBlock,
        ExerciseWidget;

const _green = Color(0xFF58CC02);
const _deepGreen = Color(0xFF287D0A);
const _ink = Color(0xFF173323);
const _muted = Color(0xFF6C7C70);
const _line = Color(0xFFDCE8D8);
const _heart = Color(0xFFE84B63);

class PracticePage extends StatefulWidget {
  final String lessonId;
  final String mode;
  const PracticePage({super.key, required this.lessonId, this.mode = 'lesson'});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  final PracticeProvider _provider = PracticeProvider(client: LearningClient());
  bool _started = false;
  bool _busy = false;
  String? _localError;
  Map<String, dynamic>? _currentQuestion;
  ExerciseAnswer? _selectedAnswer;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _localError = null;
    });
    final ok = await _provider.start(widget.lessonId, mode: widget.mode);
    if (!mounted) return;
    final questions = _provider.attempt?.questions ?? [];
    setState(() {
      _busy = false;
      if (!ok) {
        _localError = _provider.error;
      } else if (questions.isEmpty) {
        _localError = 'Esta lección todavía no tiene preguntas disponibles.';
      } else {
        _started = true;
        _currentQuestion = questions.first;
        _selectedAnswer = _initialAnswer(questions.first);
      }
    });
  }

  void _selectAnswer(ExerciseAnswer answer) {
    if (_busy || _provider.showingFeedback) return;
    setState(() {
      _selectedAnswer = answer;
      _localError = null;
    });
  }

  ExerciseAnswer? _initialAnswer(Map<String, dynamic> question) {
    if (question['type'] != 'order_code') return null;
    final payload = question['payload'] as Map<String, dynamic>? ?? {};
    final blocks = List<Map<String, dynamic>>.from(payload['blocks'] ?? []);
    return ListAnswer(blocks.map((block) => block['id'] as String).toList());
  }

  dynamic _responseFor(ExerciseAnswer answer) => switch (answer) {
        SingleAnswer value => value.value,
        BooleanAnswer value => value.value,
        ListAnswer value => value.values,
        PairsAnswer value => value.pairs,
        _ => null,
      };

  bool get _hasSelection {
    final answer = _selectedAnswer;
    if (answer == null) return false;
    return switch (answer) {
      SingleAnswer value => value.value.isNotEmpty,
      BooleanAnswer() => true,
      ListAnswer value => value.values.isNotEmpty,
      PairsAnswer value => value.pairs.length ==
          ((_currentQuestion?['payload'] as Map<String, dynamic>?)?['left']
                  as List<dynamic>?)
              ?.length,
      _ => false,
    };
  }

  Future<void> _checkAnswer() async {
    final question = _currentQuestion;
    final answer = _selectedAnswer;
    if (question == null || answer == null || !_hasSelection || _busy) return;

    setState(() {
      _busy = true;
      _localError = null;
    });
    await _provider.answer(
      question['id'] as String,
      _responseFor(answer),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _localError = _provider.error;
    });
  }

  Future<void> _continue() async {
    if (_provider.lastAnswer?.attemptStatus == 'failed') {
      await _finish();
      return;
    }

    final index = _provider.currentQuestionIndex;
    final questions = _provider.attempt?.questions ?? [];
    if (index + 1 < questions.length) {
      final next = questions[index + 1];
      _provider.nextQuestion();
      setState(() {
        _currentQuestion = next;
        _selectedAnswer = _initialAnswer(next);
        _localError = null;
      });
      return;
    }
    await _finish();
  }

  Future<void> _finish() async {
    setState(() {
      _busy = true;
      _localError = null;
    });
    final result = await _provider.finish();
    if (!mounted) return;
    if (result == null) {
      setState(() {
        _busy = false;
        _localError = _provider.error;
      });
      return;
    }
    context.go('/result/${widget.lessonId}', extra: {
      'status': result.status,
      'score': result.score,
      'xp_awarded': result.xpAwarded,
      'lives': result.lives,
      'unlocked_lesson_id': result.unlockedLessonId,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isReview = widget.mode == 'review';
    if (!_started) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _leavePractice(context),
          ),
          title: Text(isReview ? 'Repaso' : 'Práctica'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE6F7D9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.code_rounded,
                        color: _deepGreen, size: 42),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isReview ? 'Un repaso rápido' : '¿Listo para practicar?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isReview
                        ? 'Vuelve a intentar las preguntas que quieres dominar.'
                        : 'Elige tu respuesta y tócala en «Comprobar» para recibir feedback.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _muted, height: 1.4),
                  ),
                  if (_localError != null) ...[
                    const SizedBox(height: 16),
                    _ErrorNotice(message: _localError!),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _start,
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: _ink),
                            )
                          : const Icon(Icons.play_arrow_rounded),
                      label: Text(_busy ? 'Preparando…' : 'Comenzar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final questions = _provider.attempt?.questions ?? [];
    final total = questions.length;
    final questionNumber = _provider.currentQuestionIndex + 1;
    final lives = _provider.attempt?.lives ?? 5;
    final answer = _provider.lastAnswer;
    final showingFeedback = _provider.showingFeedback && answer != null;
    final finalAnswer = answer?.attemptStatus == 'failed';
    final question = _currentQuestion;

    if (question == null || total == 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Práctica')),
        body: Center(
          child: Text(_localError ?? 'No hay una pregunta para mostrar.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Salir de la práctica',
          icon: const Icon(Icons.close_rounded),
          onPressed: _busy ? null : () => _leavePractice(context),
        ),
        title: Text(isReview ? 'Repaso' : 'Lección'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: _LivesBadge(lives: lives, protected: isReview),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: questionNumber / total,
                          minHeight: 11,
                          backgroundColor: const Color(0xFFE4EDE0),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(_green),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$questionNumber/$total',
                      style: const TextStyle(
                        color: _muted,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                if (isReview) ...[
                  const SizedBox(height: 8),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'El repaso no consume vidas',
                      style: TextStyle(
                          color: _deepGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _questionTypeLabel(question['type'] as String? ?? ''),
                    style: const TextStyle(
                      color: _deepGreen,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .7,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    question['prompt'] as String? ?? 'Resuelve el ejercicio',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: _ink,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                  ),
                  if (question['code'] != null) ...[
                    const SizedBox(height: 18),
                    CodeBlock(code: question['code'] as String?),
                  ],
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: _line, width: 1.5),
                    ),
                    child: AbsorbPointer(
                      absorbing: _busy || showingFeedback,
                      child: ExerciseWidget(
                        key: ValueKey(question['id']),
                        payload:
                            (question['payload'] ?? {}) as Map<String, dynamic>,
                        type: question['type'] as String,
                        onAnswer: _selectAnswer,
                      ),
                    ),
                  ),
                  if (_localError != null) ...[
                    const SizedBox(height: 12),
                    _ErrorNotice(message: _localError!),
                  ],
                  if (showingFeedback) ...[
                    const SizedBox(height: 14),
                    _FeedbackCard(
                      correct: answer.correct,
                      explanation: answer.explanation,
                      correctResponse: answer.correctResponse,
                      livesLost: !isReview && !answer.correct,
                      remainingLives: lives,
                      exhausted: finalAnswer,
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: SizedBox(
              width: double.infinity,
              child: showingFeedback
                  ? FilledButton.icon(
                      onPressed: _busy ? null : _continue,
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: _ink),
                            )
                          : Icon(finalAnswer
                              ? Icons.flag_rounded
                              : Icons.arrow_forward_rounded),
                      label: Text(finalAnswer
                          ? 'Ver resultados'
                          : questionNumber == total
                              ? 'Terminar lección'
                              : 'Continuar'),
                    )
                  : FilledButton.icon(
                      onPressed: _busy || !_hasSelection ? null : _checkAnswer,
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: _ink),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(_busy ? 'Comprobando…' : 'Comprobar'),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _leavePractice(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go('/lesson/${widget.lessonId}');
  }

  String _questionTypeLabel(String type) => switch (type) {
        'single_choice' => 'ELIGE UNA RESPUESTA',
        'multiple_choice' => 'ELIGE TODAS LAS CORRECTAS',
        'true_false' => 'VERDADERO O FALSO',
        'order_code' => 'ORDENA EL CÓDIGO',
        'match_pairs' => 'UNE LOS CONCEPTOS',
        'predict_output' => 'PREDICE EL RESULTADO',
        'find_error' => 'ENCUENTRA EL ERROR',
        'fill_choice' => 'COMPLETA EL CÓDIGO',
        _ => 'PREGUNTA',
      };
}

class _LivesBadge extends StatelessWidget {
  final int lives;
  final bool protected;
  const _LivesBadge({required this.lives, required this.protected});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: protected ? const Color(0xFFE6F7D9) : const Color(0xFFFFEEF0),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: protected
                  ? const Color(0xFFCBE8BB)
                  : const Color(0xFFF7D1D7)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: Icon(
                  i < lives ? Icons.favorite_rounded : Icons.favorite_border,
                  size: 15,
                  color: i < lives ? _heart : const Color(0xFFB8C2BB),
                ),
              ),
            const SizedBox(width: 3),
            Text(
              protected ? 'Repaso' : '$lives/5',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: protected ? _deepGreen : _ink,
              ),
            ),
          ],
        ),
      );
}

class _FeedbackCard extends StatelessWidget {
  final bool correct;
  final String explanation;
  final dynamic correctResponse;
  final bool livesLost;
  final int remainingLives;
  final bool exhausted;

  const _FeedbackCard({
    required this.correct,
    required this.explanation,
    required this.correctResponse,
    required this.livesLost,
    required this.remainingLives,
    required this.exhausted,
  });

  @override
  Widget build(BuildContext context) {
    final color = correct ? _deepGreen : const Color(0xFFB9384D);
    final background =
        correct ? const Color(0xFFEAF8E3) : const Color(0xFFFFEEF0);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .24), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  correct ? '¡Muy bien!' : 'Casi, sigue aprendiendo',
                  style: TextStyle(
                      color: color, fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          if (!correct) ...[
            const SizedBox(height: 10),
            Text('Respuesta correcta: ${_formatResponse(correctResponse)}',
                style:
                    const TextStyle(color: _ink, fontWeight: FontWeight.w800)),
          ],
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(explanation,
                style: const TextStyle(color: _ink, height: 1.35)),
          ],
          if (livesLost) ...[
            const SizedBox(height: 10),
            Text(
              exhausted
                  ? 'Te quedaste sin vidas. Revisa tu resultado.'
                  : '−1 vida · te quedan $remainingLives',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatResponse(dynamic value) {
    if (value == null) return '—';
    if (value is Map || value is List) return value.toString();
    if (value is bool) return value ? 'Verdadero' : 'Falso';
    return value.toString();
  }
}

class _ErrorNotice extends StatelessWidget {
  final String message;
  const _ErrorNotice({required this.message});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEEF0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF7D1D7)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded,
                color: Color(0xFFB9384D), size: 19),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message,
                  style:
                      const TextStyle(color: Color(0xFF842A3A), height: 1.3)),
            ),
          ],
        ),
      );
}
