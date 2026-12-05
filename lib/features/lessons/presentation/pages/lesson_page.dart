/// Pantalla de teoría de lección.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';


class LessonPage extends StatefulWidget {
  final String lessonId;
  const LessonPage({super.key, required this.lessonId});
  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  bool _loading = true;
  Map<String, dynamic>? _lesson;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // TODO: conectar con LessonRepository cuando se integre DI
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _lesson = {
        'id': widget.lessonId,
        'title': 'Lección de ejemplo',
        'theory': 'Esta es la teoría de la lección. Contenido educativo breve de 3-7 minutos.',
        'question_count': 5,
      };
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lección')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _lesson!['title'] as String,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _lesson!['theory'] as String,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/practice/${widget.lessonId}'),
                      child: const Text('Comenzar ejercicios'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
