/// Repository de notas (interfaz de dominio).
import '../entities/note_entity.dart';

abstract class NoteRepository {
  Future<List<NoteEntity>> getNotes();
  Future<NoteEntity> createNote(String title, String body);
  Future<NoteEntity> getNote(String noteId);
  Future<NoteEntity> updateNote(String noteId, {String? title, String? body});
  Future<void> deleteNote(String noteId);
}
