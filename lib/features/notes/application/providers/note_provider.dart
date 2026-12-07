/// Provider de notas (gestión de estado).
import 'package:flutter/foundation.dart';
import '../../../../core/exceptions/api_error_message.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/note_repository.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../data/datasources/note_remote_datasource.dart';
import '../../../../core/clients/learning_client.dart';

class NoteProvider extends ChangeNotifier {
  final NoteRepository _repository;

  List<NoteEntity> _notes = [];
  bool _loading = false;
  String? _error;

  NoteProvider({required LearningClient client})
      : _repository = NoteRepositoryImpl(
          remote: NoteRemoteDataSource(client: client),
        );

  List<NoteEntity> get notes => _notes;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _notes = await _repository.getNotes();
      return true;
    } catch (e) {
      _error = _message(e);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<NoteEntity?> create(String title, String body) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final note = await _repository.createNote(title, body);
      _notes.add(note);
      return note;
    } catch (e) {
      _error = _message(e);
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> update(String noteId, {String? title, String? body}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final updated =
          await _repository.updateNote(noteId, title: title, body: body);
      _notes = _notes.map((n) => n.id == noteId ? updated : n).toList();
      return true;
    } catch (e) {
      _error = _message(e);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String noteId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.deleteNote(noteId);
      _notes = _notes.where((n) => n.id != noteId).toList();
      return true;
    } catch (e) {
      _error = _message(e);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _message(Object error) => apiErrorMessage(error);
}
