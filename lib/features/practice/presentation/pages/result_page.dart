/// Pantalla de resultado: precisión, XP y siguiente.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


class ResultPage extends StatelessWidget {
  final String lessonId;
  final Map<String, dynamic> result;
  const ResultPage({super.key, required this.lessonId, required this.result});
  @override
  Widget build(BuildContext context) {
    final status = result['status'] as String? ?? 'desconocido';
    final score = result['score'] as int? ?? 0;
    final xp = result['xp_awarded'] as int? ?? 0;
    final lives = result['lives'] as int? ?? 0;
    final unlocked = result['unlocked_lesson_id'] as String?;

    final passed = status == 'passed';

    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              passed ? Icons.check_circle : Icons.cancel,
              color: passed ? Colors.green : Colors.red,
              size: 80,
            ),
            const SizedBox(height: 24),
            Text(
              passed ? '¡Lección aprobada!' : 'Lección no aprobada',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Precisión: $score %',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('XP obtenidos: $xp'),
            const SizedBox(height: 4),
            Text('Vidas restantes: $lives'),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (unlocked != null) {
                    context.go('/lesson/$unlocked');
                  } else {
                    context.go('/home');
                  }
                },
                child: Text(passed ? 'Siguiente lección' : 'Volver al inicio'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/lesson/$lessonId'),
              child: const Text('Salir'),
            ),
          ],
        ),
      ),
    );
  }
}
