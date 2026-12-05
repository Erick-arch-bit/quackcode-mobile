/// Use cases de notas.
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/note_repository.dart';

class GetNotesUseCase {
  final NoteRepository repository;
  GetNotesUseCase(this.repository);
  Future<List<NoteEntity>> call() => repository.getNotes();
}

class CreateNoteUseCase {
  final NoteRepository repository;
  CreateNoteUseCase(this.repository);
  Future<NoteEntity> call(String title, String body) =>
      repository.createNote(title, body);
}

class GetNoteUseCase {
  final NoteRepository repository;
  GetNoteUseCase(this.repository);
  Future<NoteEntity> call(String noteId) => repository.getNote(noteId);
}

class UpdateNoteUseCase {
  final NoteRepository repository;
  UpdateNoteUseCase(this.repository);
  Future<NoteEntity> call(String noteId, {String? title, String? body}) =>
      repository.updateNote(noteId, title: title, body: body);
}

class DeleteNoteUseCase {
  final NoteRepository repository;
  DeleteNoteUseCase(this.repository);
  Future<void> call(String noteId) => repository.deleteNote(noteId);
}
