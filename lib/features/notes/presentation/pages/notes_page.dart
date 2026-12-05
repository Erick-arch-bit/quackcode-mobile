import 'package:flutter/material.dart';
import '../../../../core/clients/learning_client.dart';
import '../../application/providers/note_provider.dart';
import '../../domain/entities/note_entity.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  late final NoteProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = NoteProvider(client: LearningClient());
    _provider.load();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _editNote([NoteEntity? note]) async {
    final formKey = GlobalKey<FormState>();
    final title = TextEditingController(text: note?.title ?? '');
    final body = TextEditingController(text: note?.body ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(note == null ? 'Nueva nota' : 'Editar nota'),
        content: SizedBox(
          width: 480,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: title,
                  autofocus: true,
                  maxLength: 100,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                      labelText: 'Título', helperText: 'De 1 a 100 caracteres'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Escribe un título'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: body,
                  maxLength: 5000,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                      labelText: 'Apunte',
                      alignLabelWithHint: true,
                      helperText: 'De 1 a 5000 caracteres'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Escribe el contenido'
                      : null,
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate())
                Navigator.pop(dialogContext, true);
            },
            child: Text(note == null ? 'Crear' : 'Guardar'),
          ),
        ],
      ),
    );
    if (saved == true && mounted) {
      final ok = note == null
          ? await _provider.create(title.text.trim(), body.text.trim()) != null
          : await _provider.update(note.id,
              title: title.text.trim(), body: body.text.trim());
      if (!ok && mounted)
        _showMessage(_provider.error ?? 'No se pudo guardar la nota');
    }
    title.dispose();
    body.dispose();
  }

  Future<void> _deleteNote(NoteEntity note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar apunte'),
        content: Text(
            '¿Quieres eliminar «${note.title}»? Esta acción no se puede deshacer.'),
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
    if (confirmed == true && mounted && !await _provider.delete(note.id)) {
      _showMessage(_provider.error ?? 'No se pudo eliminar la nota');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mis apuntes')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _provider.loading ? null : () => _editNote(),
          icon: const Icon(Icons.add),
          label: const Text('Nuevo apunte'),
        ),
        body: AnimatedBuilder(
          animation: _provider,
          builder: (context, _) {
            if (_provider.loading && _provider.notes.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                    semanticsLabel: 'Cargando apuntes'),
              );
            }
            if (_provider.error != null && _provider.notes.isEmpty) {
              return _FailureState(
                  message: _provider.error!, onRetry: _provider.load);
            }
            if (_provider.notes.isEmpty) {
              return const _EmptyState(
                  icon: Icons.sticky_note_2_outlined,
                  message:
                      'Aún no tienes apuntes. Guarda aquí ideas importantes de tus lecciones.');
            }
            return RefreshIndicator(
              onRefresh: _provider.load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: _provider.notes.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final note = _provider.notes[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      title: Text(note.title,
                          style: Theme.of(context).textTheme.titleMedium),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(note.body,
                            maxLines: 3, overflow: TextOverflow.ellipsis),
                      ),
                      isThreeLine: note.body.length > 55,
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Acciones de ${note.title}',
                        onSelected: (action) => action == 'edit'
                            ? _editNote(note)
                            : _deleteNote(note),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                          PopupMenuItem(
                              value: 'delete', child: Text('Eliminar')),
                        ],
                      ),
                      onTap: () => _editNote(note),
                    ),
                  );
                },
              ),
            );
          },
        ),
      );
}

class _FailureState extends StatelessWidget {
  final String message;
  final Future<bool> Function() onRetry;
  const _FailureState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_outlined, size: 40),
            const SizedBox(height: 12),
            Text('No se pudieron cargar los apuntes',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar')),
          ]),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge),
          ]),
        ),
      );
}
