import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clients/learning_client.dart';

class CourseDetailPage extends StatefulWidget {
  final String courseId;
  const CourseDetailPage({super.key, required this.courseId});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  final LearningClient _client = LearningClient();
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _units = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      await _client.enrollCourse(courseId: widget.courseId);
      final units = await _client.getUnits(courseId: widget.courseId);
      if (!mounted) return;
      setState(() {
        _units = units.cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() { _error = 'No se pudo abrir el curso. Revisa tu conexión e inténtalo de nuevo.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ruta del curso')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: _load, child: const Text('Reintentar')),
                    ]),
                  ))
                : _units.isEmpty
                    ? const Center(child: Text('Este curso todavía no tiene lecciones.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _units.length,
                        itemBuilder: (context, index) {
                          final unit = _units[index];
                          final lessons = (unit['lessons'] as List<dynamic>? ?? [])
                              .cast<Map<String, dynamic>>();
                          return Card(
                            child: ExpansionTile(
                              initiallyExpanded: index == 0,
                              title: Text(unit['title'] as String? ?? 'Unidad'),
                              subtitle: Text('${lessons.length} lecciones'),
                              children: lessons.map((lesson) {
                                final status = lesson['status'] as String? ?? 'locked';
                                final passed = status == 'passed';
                                final locked = status == 'locked';
                                return ListTile(
                                  leading: Icon(passed
                                      ? Icons.check_circle
                                      : locked
                                          ? Icons.lock_outline
                                          : Icons.play_circle_outline),
                                  title: Text(lesson['title'] as String? ?? 'Lección'),
                                  subtitle: Text(passed ? 'Completada' : locked ? 'Completa la anterior para desbloquear' : 'Disponible'),
                                  enabled: !locked,
                                  onTap: locked
                                      ? null
                                      : () => context.push('/lesson/${lesson['id']}'),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
      );
}
