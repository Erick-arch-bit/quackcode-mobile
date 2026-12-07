/// Implementación del repository de notas.
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_remote_datasource.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteRemoteDataSource remote;
  NoteRepositoryImpl({required this.remote});

  @override
  Future<List<NoteEntity>> getNotes() async {
    final data = await remote.getNotes();
    return data
        .map((e) => NoteEntity(
              id: e['id'] as String,
              title: e['title'] as String,
              body: e['body'] as String,
              createdAt: _date(e['created_at']),
              updatedAt: _date(e['updated_at']),
            ))
        .toList();
  }

  @override
  Future<NoteEntity> createNote(String title, String body) async {
    final data = await remote.createNote(title, body);
    return _toEntity(data);
  }

  @override
  Future<NoteEntity> getNote(String noteId) async {
    final data = await remote.getNote(noteId);
    return _toEntity(data);
  }

  @override
  Future<NoteEntity> updateNote(String noteId,
      {String? title, String? body}) async {
    final data = await remote.updateNote(noteId, title: title, body: body);
    return _toEntity(data);
  }

  @override
  Future<void> deleteNote(String noteId) async {
    await remote.deleteNote(noteId);
  }

  NoteEntity _toEntity(Map<String, dynamic> data) => NoteEntity(
        id: data['id'] as String,
        title: data['title'] as String,
        body: data['body'] as String,
        createdAt: _date(data['created_at']),
        updatedAt: _date(data['updated_at']),
      );

  DateTime? _date(dynamic value) =>
      value is String ? DateTime.tryParse(value) : null;
}
