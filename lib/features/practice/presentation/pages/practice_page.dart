/// Pantalla de práctica: muestra una pregunta, código, botón Comprobar, feedback y Continuar.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/clients/learning_client.dart';
import '../../application/providers/practice_provider.dart';
import '../../presentation/widgets/exercise_widgets.dart'
    show ExerciseAnswer, SingleAnswer, BooleanAnswer, ListAnswer, PairsAnswer, CodeBlock, ExerciseWidget;

class PracticePage extends StatefulWidget {
  final String lessonId;
  const PracticePage({super.key, required this.lessonId});
  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  final PracticeProvider _provider = PracticeProvider(client: LearningClient());
  bool _started = false;
  Map<String, dynamic>? _currentQuestion;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final ok = await _provider.start(widget.lessonId, mode: 'lesson');
    if (!ok) return;
    setState(() {
      _started = true;
      final qs = _provider.attempt?.questions;
      _currentQuestion = qs != null && qs.isNotEmpty ? qs.first : null;
    });
  }

  void _onAnswer(ExerciseAnswer answer) {
    dynamic response;
    if (answer is SingleAnswer) response = answer.value;
    else if (answer is BooleanAnswer) response = answer.value;
    else if (answer is ListAnswer) response = answer.values;
    else if (answer is PairsAnswer) response = answer.pairs;
    _provider.answer(_currentQuestion!['id'] as String, response);
  }

  void _next() {
    final idx = _provider.currentQuestionIndex;
    final questions = _provider.attempt?.questions ?? [];
    if (idx + 1 < questions.length) {
      _provider.nextQuestion();
      setState(() {
        _currentQuestion = questions[idx + 1];
      });
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final result = await _provider.finish();
    if (result == null) return;
    if (mounted) {
      context.go('/result/${widget.lessonId}', extra: {
        'status': result.status,
        'score': result.score,
        'xp_awarded': result.xpAwarded,
        'lives': result.lives,
        'unlocked_lesson_id': result.unlockedLessonId,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) {
      return Scaffold(
        appBar: AppBar(title: const Text('Práctica')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Iniciar intento de ejercicios'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _start, child: const Text('Comenzar')),
            ],
          ),
        ),
      );
    }

    if (_provider.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.favorite, color: Colors.red, size: 20),
            const SizedBox(width: 8),
            Text('Vidas: ${_provider.attempt?.lives ?? 5}'),
            const Spacer(),
            Text('Pregunta ${_provider.currentQuestionIndex + 1}/${_provider.attempt?.questions.length ?? 0}'),
          ],
        ),
      ),
      if (_currentQuestion!['code'] != null)
        CodeBlock(code: _currentQuestion!['code'] as String?),
      const SizedBox(height: 16),
      if (_currentQuestion!['prompt'] != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            _currentQuestion!['prompt'] as String,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      const SizedBox(height: 16),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ExerciseWidget(
            payload: (_currentQuestion!['payload'] ?? {}) as Map<String, dynamic>,
            type: _currentQuestion!['type'] as String,
            onAnswer: _onAnswer,
          ),
        ),
      ),
      if (_provider.showingFeedback && _provider.lastAnswer != null)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _provider.lastAnswer!.correct
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _provider.lastAnswer!.correct ? '¡Correcto!' : 'Incorrecto',
                  style: TextStyle(
                    color: _provider.lastAnswer!.correct
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Respuesta correcta: ${_provider.lastAnswer!.correctResponse}',
                ),
                const SizedBox(height: 8),
                Text(_provider.lastAnswer!.explanation),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _next,
                    child: const Text('Continuar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      if (!_provider.showingFeedback)
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _provider.lastAnswer == null ? null : _next,
              child: const Text('Comprobar'),
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Práctica'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.pop(),
          ),
        ],
      ),
      body: Column(children: children),
    );
  }
}
