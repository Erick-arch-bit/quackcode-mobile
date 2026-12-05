/// Pantalla de catálogo de cursos.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});
  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  List<Map<String, dynamic>> _courses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _courses = [
        {'id': '1', 'title': 'Fundamentos de Programación', 'status': 'published'},
        {'id': '2', 'title': 'Python Primeros Pasos', 'status': 'published'},
      ];
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cursos')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _courses.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(_courses[i]['title'] as String),
                subtitle: Text('Estado: ${_courses[i]['status']}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/courses/${_courses[i]['id']}'),
              ),
            ),
    );
  }
}
