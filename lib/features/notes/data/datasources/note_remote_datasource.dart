/// Datasource remoto de notas.
import '../../../../core/clients/learning_client.dart';

class NoteRemoteDataSource {
  final LearningClient client;
  NoteRemoteDataSource({required this.client});

  Future<List<dynamic>> getNotes() async {
    return client.getNotes();
  }

  Future<Map<String, dynamic>> createNote(String title, String body) async {
    return client.createNote(title: title, body: body);
  }

  Future<Map<String, dynamic>> getNote(String noteId) async {
    return client.getNote(noteId: noteId);
  }

  Future<Map<String, dynamic>> updateNote(String noteId,
      {String? title, String? body}) async {
    return client.updateNote(noteId: noteId, title: title, body: body);
  }

  Future<void> deleteNote(String noteId) async {
    return client.deleteNote(noteId: noteId);
  }
}
