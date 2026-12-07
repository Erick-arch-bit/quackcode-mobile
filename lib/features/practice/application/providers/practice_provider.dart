/// Provider de práctica (gestión de estado del intento activo).
import 'package:flutter/foundation.dart';
import '../../../../core/exceptions/api_error_message.dart';
import '../../domain/entities/attempt_entity.dart';
import '../../domain/entities/answer_result.dart';
import '../../domain/entities/finish_result.dart';
import '../../domain/repositories/attempt_repository.dart';
import '../../data/repositories/attempt_repository_impl.dart';
import '../../data/datasources/attempt_remote_datasource.dart';
import '../../../../core/clients/learning_client.dart';

class PracticeProvider extends ChangeNotifier {
  final AttemptRepository _repository;

  AttemptEntity? _attempt;
  bool _loading = false;
  String? _error;
  int _currentQuestionIndex = 0;
  bool _showingFeedback = false;
  AnswerResult? _lastAnswer;

  PracticeProvider({required LearningClient client})
      : _repository = AttemptRepositoryImpl(
          remote: AttemptRemoteDataSource(client: client),
        );

  AttemptEntity? get attempt => _attempt;
  bool get loading => _loading;
  String? get error => _error;
  int get currentQuestionIndex => _currentQuestionIndex;
  bool get showingFeedback => _showingFeedback;
  AnswerResult? get lastAnswer => _lastAnswer;

  Future<bool> start(String lessonId, {String mode = 'lesson'}) async {
    _loading = true;
    _error = null;
    _currentQuestionIndex = 0;
    _showingFeedback = false;
    _lastAnswer = null;
    notifyListeners();
    try {
      _attempt = await _repository.startAttempt(lessonId, mode: mode);
      return true;
    } catch (e) {
      _error = apiErrorMessage(e);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> answer(String questionId, dynamic response) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _lastAnswer = await _repository.answerQuestion(
        _attempt!.id,
        questionId,
        response,
      );
      _attempt = _attempt!.copyWith(lives: _lastAnswer!.lives);
      _showingFeedback = true;
      return _lastAnswer!.correct;
    } catch (e) {
      _error = apiErrorMessage(e);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<FinishResult?> finish() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.finishAttempt(_attempt!.id);
      _showingFeedback = false;
      return result;
    } catch (e) {
      _error = apiErrorMessage(e);
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> abandon() async {
    _loading = true;
    notifyListeners();
    try {
      await _repository.abandonAttempt(_attempt!.id);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentQuestionIndex < (_attempt?.questions.length ?? 0) - 1) {
      _currentQuestionIndex++;
    }
    _showingFeedback = false;
    _lastAnswer = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
