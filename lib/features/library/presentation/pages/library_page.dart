import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/clients/learning_client.dart';
import '../../../../core/exceptions/api_error_message.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _client = LearningClient();
  final _search = TextEditingController();
  List<dynamic> _courses = [];
  List<dynamic> _concepts = [];
  String? _nextCursor;
  String? _courseId;
  String? _error;
  bool _loading = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _courses = await _client.getCourses();
      await _loadConcepts();
    } catch (error) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = _friendly(error);
        });
    }
  }

  Future<void> _loadConcepts({bool append = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _client.getConceptsPage(
        courseId: _courseId,
        q: _search.text.trim().isEmpty ? null : _search.text.trim(),
        limit: 50,
        cursor: append ? _nextCursor : null,
      );
      final items = page['items'] as List<dynamic>;
      if (mounted) {
        setState(() {
          _concepts = append ? [..._concepts, ...items] : items;
          _nextCursor = page['next_cursor'] as String?;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = _friendly(error);
        });
    }
  }

  String _friendly(Object error) => apiErrorMessage(error);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Biblioteca de conceptos')),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(children: [
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: 'Buscar conceptos',
                  hintText: 'Por nombre o definición',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                      tooltip: 'Limpiar búsqueda',
                      onPressed: () {
                        _search.clear();
                        _loadConcepts();
                      },
                      icon: const Icon(Icons.clear)),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) {
                  _debounce?.cancel();
                  _debounce =
                      Timer(const Duration(milliseconds: 350), _loadConcepts);
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: _courseId,
                decoration: const InputDecoration(
                    labelText: 'Curso',
                    border: OutlineInputBorder(),
                    isDense: true),
                items: [
                  const DropdownMenuItem<String?>(
                      value: null, child: Text('Todos los cursos')),
                  ..._courses.map((course) => DropdownMenuItem<String?>(
                      value: course['id'] as String,
                      child: Text(course['title'] as String,
                          overflow: TextOverflow.ellipsis))),
                ],
                onChanged: (value) {
                  setState(() => _courseId = value);
                  _loadConcepts();
                },
              ),
            ]),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Expanded(
                child: Center(
                    child: Padding(
                        padding: const EdgeInsets.all(24),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.cloud_off_outlined, size: 40),
                          const SizedBox(height: 12),
                          Text(_error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                              onPressed: _loadConcepts,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reintentar')),
                        ]))))
          else if (!_loading && _concepts.isEmpty)
            const Expanded(
                child: Center(
                    child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                            'No hay conceptos que coincidan con tu búsqueda.',
                            textAlign: TextAlign.center))))
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadConcepts,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: _concepts.length + (_nextCursor == null ? 0 : 1),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == _concepts.length) {
                      return Center(
                        child: TextButton.icon(
                          onPressed: _loading
                              ? null
                              : () => _loadConcepts(append: true),
                          icon: const Icon(Icons.expand_more),
                          label: const Text('Cargar más conceptos'),
                        ),
                      );
                    }
                    final concept = _concepts[index] as Map<String, dynamic>;
                    Map<String, dynamic>? course;
                    for (final item in _courses) {
                      if (item['id'] == concept['course_id']) {
                        course = item as Map<String, dynamic>;
                        break;
                      }
                    }
                    return Card(
                      child: ExpansionTile(
                        leading: const Icon(Icons.menu_book_outlined),
                        title: Text(concept['title'] as String,
                            style: Theme.of(context).textTheme.titleMedium),
                        subtitle: course == null
                            ? null
                            : Text(course['title'] as String),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(concept['definition'] as String),
                          if (concept['example'] != null &&
                              (concept['example'] as String).isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text('Ejemplo',
                                style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 4),
                            SelectableText(concept['example'] as String,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontFamily: 'monospace')),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
        ]),
      );
}
