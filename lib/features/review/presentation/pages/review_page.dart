/// Pantalla de repaso: preguntas pendientes agrupadas por lección.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key});
  @override
  Widget build(BuildContext context) {
    // Datos de ejemplo; se conectará con ReviewRepository en fase posterior
    final items = [
      {'lessonId': '1', 'lessonTitle': 'Condicionales', 'questionId': 'q1', 'prompt': '¿Qué imprime?'},
      {'lessonId': '2', 'lessonTitle': 'Ciclos', 'questionId': 'q2', 'prompt': 'Completa el código'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Repaso')),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(items[i]['lessonTitle'] as String),
          subtitle: Text(items[i]['prompt'] as String),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/practice/${items[i]['lessonId']}'),
        ),
      ),
    );
  }
}
