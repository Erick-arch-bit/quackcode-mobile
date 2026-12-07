/// Pantalla de catálogo de cursos.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/clients/learning_client.dart';
import '../../../../core/exceptions/api_error_message.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});
  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  final LearningClient _client = LearningClient();
  List<Map<String, dynamic>> _courses = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final courses = await _client.getCourses();
      if (!mounted) return;
      setState(() {
        _courses = courses.cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = apiErrorMessage(error);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cursos')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_error!),
                  const SizedBox(height: 12),
                  FilledButton(
                      onPressed: _load, child: const Text('Reintentar')),
                ]))
              : _courses.isEmpty
                  ? const Center(
                      child: Text('Todavía no hay cursos publicados.'))
                  : ListView.builder(
                      itemCount: _courses.length,
                      itemBuilder: (_, i) => ListTile(
                        title: Text(_courses[i]['title'] as String),
                        subtitle: Text('Estado: ${_courses[i]['status']}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            context.push('/courses/${_courses[i]['id']}'),
                      ),
                    ),
    );
  }
}
