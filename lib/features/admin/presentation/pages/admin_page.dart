import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../core/clients/auth_client.dart';
import '../../../../core/clients/learning_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../practice/presentation/widgets/exercise_widgets.dart';

class _FieldSpec {
  final String key;
  final String label;
  final bool multiline;
  final bool json;
  final bool optional;
  const _FieldSpec(this.key, this.label,
      {this.multiline = false, this.json = false, this.optional = false});
}

class _CollectionSpec {
  final String key;
  final String label;
  final List<_FieldSpec> fields;
  const _CollectionSpec(this.key, this.label, this.fields);
}

const _collections = <_CollectionSpec>[
  _CollectionSpec('courses', 'Cursos', [
    _FieldSpec('slug', 'Identificador URL'),
    _FieldSpec('title', 'Título'),
    _FieldSpec('description', 'Descripción', multiline: true),
    _FieldSpec('language', 'Idioma'),
    _FieldSpec('version', 'Versión'),
  ]),
  _CollectionSpec('units', 'Unidades', [
    _FieldSpec('course_id', 'ID del curso'),
    _FieldSpec('position', 'Posición'),
    _FieldSpec('title', 'Título'),
  ]),
  _CollectionSpec('lessons', 'Lecciones', [
    _FieldSpec('unit_id', 'ID de la unidad'),
    _FieldSpec('position', 'Posición'),
    _FieldSpec('title', 'Título'),
    _FieldSpec('theory', 'Teoría', multiline: true),
  ]),
  _CollectionSpec('questions', 'Preguntas', [
    _FieldSpec('lesson_id', 'ID de la lección'),
    _FieldSpec('position', 'Posición'),
    _FieldSpec('type', 'Tipo'),
    _FieldSpec('prompt', 'Enunciado', multiline: true),
    _FieldSpec('code', 'Código de ejemplo', multiline: true, optional: true),
    _FieldSpec('payload', 'Contenido público (JSON)',
        multiline: true, json: true),
    _FieldSpec('answer_key', 'Respuesta correcta (JSON)',
        multiline: true, json: true),
    _FieldSpec('explanation', 'Explicación', multiline: true),
  ]),
  _CollectionSpec('concepts', 'Conceptos', [
    _FieldSpec('course_id', 'ID del curso'),
    _FieldSpec('title', 'Concepto'),
    _FieldSpec('definition', 'Definición', multiline: true),
    _FieldSpec('example', 'Ejemplo', multiline: true, optional: true),
  ]),
];

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _auth = AuthClient();
  final _learning = LearningClient();
  final _storage = SecureStorage();
  _CollectionSpec _selected = _collections.first;
  List<dynamic> _records = [];
  List<dynamic> _allCourses = [];
  List<dynamic> _allUnits = [];
  List<dynamic> _allLessons = [];
  bool _loading = true;
  bool _authorized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final token = await _storage.readAccessToken();
      if (token == null || token.isEmpty)
        throw Exception('Inicia sesión para administrar contenido.');
      final profile = await _auth.getProfile(accessToken: token);
      if (profile['role'] != 'admin') {
        if (mounted)
          setState(() {
            _authorized = false;
            _loading = false;
          });
        return;
      }
      _authorized = true;
      await _loadRecords();
    } catch (error) {
      if (mounted)
        setState(() {
          _error = _friendly(error);
          _loading = false;
        });
    }
  }

  Future<void> _loadRecords() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<List<dynamic>>([
        _learning.adminList(_selected.key),
        _learning.adminList('courses'),
        _learning.adminList('units'),
        _learning.adminList('lessons'),
      ]);
      if (mounted)
        setState(() {
          _records = results[0];
          _allCourses = results[1];
          _allUnits = results[2];
          _allLessons = results[3];
          _loading = false;
        });
    } catch (error) {
      if (mounted)
        setState(() {
          _error = _friendly(error);
          _loading = false;
        });
    }
  }

  String _friendly(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  List<Map<String, dynamic>> _optionsFor(String field) {
    if (field == 'course_id') {
      return _allCourses
          .where((course) => course['status'] == 'draft')
          .cast<Map<String, dynamic>>()
          .toList();
    }
    if (field == 'unit_id') {
      return _allUnits
          .map((unit) {
            final course = _allCourses
                .where((item) => item['id'] == unit['course_id'])
                .firstOrNull;
            return {
              ...unit as Map<String, dynamic>,
              '_label': '${unit['title']} · ${course?['title'] ?? 'Curso'}'
            };
          })
          .where((unit) => _isDraftCourse(unit['course_id'] as String?))
          .toList();
    }
    if (field == 'lesson_id') {
      return _allLessons.map((lesson) {
        final unit = _allUnits
            .where((item) => item['id'] == lesson['unit_id'])
            .firstOrNull;
        return {
          ...lesson as Map<String, dynamic>,
          '_label': '${lesson['title']} · ${unit?['title'] ?? 'Unidad'}'
        };
      }).where((lesson) {
        final unit = _allUnits
            .where((item) => item['id'] == lesson['unit_id'])
            .firstOrNull;
        return _isDraftCourse(unit?['course_id'] as String?);
      }).toList();
    }
    return [];
  }

  bool _isEditable(Map<String, dynamic> record) {
    if (_selected.key == 'courses') return record['status'] == 'draft';
    String? courseId;
    if (_selected.key == 'units' || _selected.key == 'concepts')
      courseId = record['course_id'] as String?;
    if (_selected.key == 'lessons') {
      final unit = _allUnits
          .where((item) => item['id'] == record['unit_id'])
          .firstOrNull;
      courseId = unit?['course_id'] as String?;
    }
    if (_selected.key == 'questions') {
      final lesson = _allLessons
          .where((item) => item['id'] == record['lesson_id'])
          .firstOrNull;
      final unit = _allUnits
          .where((item) => item['id'] == lesson?['unit_id'])
          .firstOrNull;
      courseId = unit?['course_id'] as String?;
    }
    return _isDraftCourse(courseId);
  }

  bool _isDraftCourse(String? courseId) {
    final course =
        _allCourses.where((item) => item['id'] == courseId).firstOrNull;
    return course != null && course['status'] == 'draft';
  }

  Map<String, dynamic> _payloadFromForm(
      _CollectionSpec collection, Map<String, String> values) {
    final result = <String, dynamic>{};
    for (final field in collection.fields) {
      final value = values[field.key]?.trim() ?? '';
      if (value.isEmpty && field.optional) {
        result[field.key] = null;
      } else if (field.key == 'position' || field.key == 'version') {
        result[field.key] = int.parse(value);
      } else if (field.json) {
        result[field.key] = jsonDecode(value);
      } else {
        result[field.key] = value;
      }
    }
    return result;
  }

  String _initialValue(_FieldSpec field, Map<String, dynamic>? record) {
    final value = record?[field.key];
    if (value != null)
      return value is String
          ? value
          : const JsonEncoder.withIndent('  ').convert(value);
    return switch (field.key) {
      'language' => 'es',
      'version' || 'position' => '1',
      'type' => 'single_choice',
      'payload' => '{\n  "options": []\n}',
      'answer_key' => '""',
      _ => '',
    };
  }

  Future<void> _openEditor([Map<String, dynamic>? record]) async {
    final values = {
      for (final field in _selected.fields)
        field.key: _initialValue(field, record)
    };
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => _AdminEditor(
        spec: _selected,
        initialValues: values,
        parentOptions: {
          'course_id': _optionsFor('course_id'),
          'unit_id': _optionsFor('unit_id'),
          'lesson_id': _optionsFor('lesson_id'),
        },
        onSave: (formValues) {
          try {
            Navigator.pop(
                dialogContext, _payloadFromForm(_selected, formValues));
          } on FormatException catch (error) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content:
                    Text('Revisa el JSON o los números: ${error.message}')));
          } on StateError catch (error) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error.message)));
          }
        },
      ),
    );
    if (result == null || !mounted) return;
    try {
      if (record == null) {
        await _learning.adminCreate(_selected.key, result);
        _message('${_selected.label}: registro creado');
      } else {
        await _learning.adminUpdate(
            _selected.key, record['id'] as String, result);
        _message('${_selected.label}: cambios guardados');
      }
      await _loadRecords();
    } catch (error) {
      _message(_friendly(error));
    }
  }

  Future<void> _delete(Map<String, dynamic> record) async {
    final title =
        (record['title'] ?? record['slug'] ?? record['prompt'] ?? record['id'])
            .toString();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar borrador'),
        content: Text(
            '¿Eliminar «$title»? El servidor solo permite borrar elementos que no estén referenciados.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton.tonal(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _learning.adminDelete(_selected.key, record['id'] as String);
      await _loadRecords();
    } catch (error) {
      _message(_friendly(error));
    }
  }

  Future<void> _courseAction(Map<String, dynamic> course, String action) async {
    try {
      final id = course['id'] as String;
      if (action == 'publish') {
        await _learning.adminPublishCourse(courseId: id);
        _message('Curso publicado');
      } else {
        await _learning.adminArchiveCourse(courseId: id);
        _message('Curso archivado');
      }
      await _loadRecords();
    } catch (error) {
      _message(_friendly(error));
    }
  }

  void _message(String value) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) {
    if (_loading && !_authorized)
      return const Scaffold(
          appBar: _AdminAppBar(),
          body: Center(
              child: CircularProgressIndicator(
                  semanticsLabel: 'Verificando acceso de administrador')));
    if (!_authorized && _error == null)
      return const Scaffold(
          appBar: _AdminAppBar(),
          body: Center(
              child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                      'Esta sección está disponible solo para administradores.',
                      textAlign: TextAlign.center))));
    return Scaffold(
      appBar: const _AdminAppBar(),
      floatingActionButton: _authorized
          ? FloatingActionButton.extended(
              onPressed: _loading ? null : () => _openEditor(),
              icon: const Icon(Icons.add),
              label: Text(
                  'Nuevo ${_selected.label.toLowerCase().replaceFirst(RegExp(r's$'), '')}'))
          : null,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            initialValue: _selected.key,
            decoration: const InputDecoration(
                labelText: 'Contenido', border: OutlineInputBorder()),
            items: _collections
                .map((item) =>
                    DropdownMenuItem(value: item.key, child: Text(item.label)))
                .toList(),
            onChanged: (key) {
              if (key == null) return;
              setState(() => _selected =
                  _collections.firstWhere((item) => item.key == key));
              _loadRecords();
            },
          ),
        ),
        if (_loading) const LinearProgressIndicator(),
        if (_error != null)
          Expanded(
              child: Center(
                  child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.cloud_off_outlined, size: 40),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                            onPressed: _checkAdmin,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar')),
                      ]))))
        else if (!_loading && _records.isEmpty)
          Expanded(
              child: Center(
                  child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                          'No hay ${_selected.label.toLowerCase()} todavía.',
                          textAlign: TextAlign.center))))
        else
          Expanded(
              child: RefreshIndicator(
                  onRefresh: _loadRecords,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: _records.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final record = _records[index] as Map<String, dynamic>;
                      final title = (record['title'] ??
                              record['slug'] ??
                              record['prompt'] ??
                              'Sin título')
                          .toString();
                      final subtitle = (record['description'] ??
                              record['theory'] ??
                              record['definition'] ??
                              record['type'] ??
                              record['id'])
                          .toString();
                      final editable = _isEditable(record);
                      final isPublished = record['status'] == 'published';
                      return Card(
                          child: ListTile(
                        title: Text(title,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text(subtitle,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Acciones para $title',
                          onSelected: (action) {
                            if (action == 'edit') _openEditor(record);
                            if (action == 'delete') _delete(record);
                            if (action == 'publish' || action == 'archive')
                              _courseAction(record, action);
                          },
                          itemBuilder: (_) => [
                            if (editable)
                              const PopupMenuItem(
                                  value: 'edit', child: Text('Editar')),
                            if (editable)
                              const PopupMenuItem(
                                  value: 'delete', child: Text('Eliminar')),
                            if (_selected.key == 'courses' &&
                                record['status'] == 'draft')
                              const PopupMenuItem(
                                  value: 'publish', child: Text('Publicar')),
                            if (_selected.key == 'courses' && isPublished)
                              const PopupMenuItem(
                                  value: 'archive', child: Text('Archivar')),
                          ],
                        ),
                        onTap: _selected.key == 'questions'
                            ? () => _showQuestionPreview(record)
                            : null,
                      ));
                    },
                  ))),
      ]),
    );
  }

  void _showQuestionPreview(Map<String, dynamic> question) {
    final payload = question['payload'];
    showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(
                  question['prompt']?.toString() ?? 'Vista previa de pregunta'),
              content: SingleChildScrollView(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                    if (question['code'] != null)
                      SelectableText(question['code'].toString(),
                          style: const TextStyle(fontFamily: 'monospace')),
                    const SizedBox(height: 12),
                    Text('Tipo: ${question['type']}'),
                    const SizedBox(height: 8),
                    SelectableText(
                        const JsonEncoder.withIndent('  ').convert(payload),
                        style: const TextStyle(fontFamily: 'monospace')),
                    const SizedBox(height: 8),
                    Text(
                        'Respuesta correcta: ${const JsonEncoder.withIndent('  ').convert(question['answer_key'])}'),
                    if (question['explanation'] != null) ...[
                      const SizedBox(height: 8),
                      Text(question['explanation'].toString())
                    ],
                  ])),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'))
              ],
            ));
  }
}

extension _FirstWhereOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}

class _AdminAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AdminAppBar();
  @override
  Widget build(BuildContext context) =>
      AppBar(title: const Text('Administrar contenido'));
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _AdminEditor extends StatefulWidget {
  final _CollectionSpec spec;
  final Map<String, String> initialValues;
  final Map<String, List<Map<String, dynamic>>> parentOptions;
  final void Function(Map<String, String>) onSave;
  const _AdminEditor(
      {required this.spec,
      required this.initialValues,
      required this.parentOptions,
      required this.onSave});

  @override
  State<_AdminEditor> createState() => _AdminEditorState();
}

class _AdminEditorState extends State<_AdminEditor> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  String _questionType = 'single_choice';

  static const _questionTypes = [
    'single_choice',
    'true_false',
    'fill_choice',
    'order_code',
    'predict_output',
    'find_error',
    'match_pairs',
    'multiple_choice'
  ];

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final entry in widget.initialValues.entries)
        entry.key: TextEditingController(text: entry.value)
    };
    _questionType = _controllers['type']?.text ?? 'single_choice';
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(
            'Editar ${widget.spec.label.toLowerCase().replaceFirst(RegExp(r's$'), '')}'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: _formKey,
            child: ListView(shrinkWrap: true, children: [
              for (final field in widget.spec.fields)
                if (widget.parentOptions[field.key]?.isNotEmpty == true)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DropdownButtonFormField<String>(
                        initialValue:
                            _controllers[field.key]?.text.isEmpty == true
                                ? null
                                : _controllers[field.key]?.text,
                        decoration: InputDecoration(labelText: field.label),
                        items: widget.parentOptions[field.key]!
                            .map((item) => DropdownMenuItem<String>(
                                value: item['id'] as String,
                                child: Text(
                                    (item['_label'] ??
                                            item['title'] ??
                                            item['id'])
                                        .toString(),
                                    overflow: TextOverflow.ellipsis)))
                            .toList(),
                        validator: (value) =>
                            value == null ? 'Selecciona un elemento' : null,
                        onChanged: (value) {
                          if (value != null)
                            _controllers[field.key]!.text = value;
                        },
                      ))
                else if (field.key == 'type')
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DropdownButtonFormField<String>(
                        initialValue: _questionType,
                        decoration: const InputDecoration(
                            labelText: 'Tipo de ejercicio'),
                        items: _questionTypes
                            .map((type) => DropdownMenuItem(
                                value: type, child: Text(type)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _questionType = value);
                            _controllers['type']!.text = value;
                          }
                        },
                      ))
                else
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        controller: _controllers[field.key],
                        minLines: field.multiline ? 3 : 1,
                        maxLines: field.multiline ? 8 : 1,
                        keyboardType: field.json
                            ? TextInputType.multiline
                            : TextInputType.text,
                        textCapitalization: field.json
                            ? TextCapitalization.none
                            : TextCapitalization.sentences,
                        decoration: InputDecoration(
                            labelText: field.label,
                            alignLabelWithHint: field.multiline,
                            helperText: field.json ? 'JSON válido' : null),
                        validator: (value) {
                          if (!field.optional &&
                              (value == null || value.trim().isEmpty))
                            return 'Campo obligatorio';
                          if (field.json &&
                              value != null &&
                              value.trim().isNotEmpty) {
                            try {
                              jsonDecode(value);
                            } catch (_) {
                              return 'Escribe JSON válido';
                            }
                          }
                          if ((field.key == 'position' ||
                                  field.key == 'version') &&
                              int.tryParse(value ?? '') == null)
                            return 'Escribe un número entero';
                          return null;
                        },
                        onChanged: (_) {
                          if (field.key == 'prompt' ||
                              field.key == 'code' ||
                              field.key == 'payload') setState(() {});
                        },
                      )),
              if (widget.spec.key == 'questions') _questionPreview(),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () {
                if (_formKey.currentState!.validate())
                  widget.onSave({
                    for (final entry in _controllers.entries)
                      entry.key: entry.value.text
                  });
              },
              child: const Text('Guardar')),
        ],
      );

  Widget _questionPreview() {
    dynamic payload;
    try {
      payload = jsonDecode(_controllers['payload']!.text);
    } catch (_) {
      payload = null;
    }
    return Card(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Vista previa',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 6),
              Text(_controllers['prompt']!.text.isEmpty
                  ? 'El enunciado aparecerá aquí.'
                  : _controllers['prompt']!.text),
              if (_controllers['code']!.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                SelectableText(_controllers['code']!.text,
                    style: const TextStyle(fontFamily: 'monospace'))
              ],
              if (payload is Map<String, dynamic>) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 220,
                  child: SingleChildScrollView(
                      child: ExerciseWidget(
                    type: _questionType,
                    payload: payload,
                    onAnswer: (_) {},
                  )),
                ),
              ],
            ])));
  }
}
