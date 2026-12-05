/// Implementación del repository de repaso.
import '../../domain/entities/review_item_entity.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource remote;
  ReviewRepositoryImpl({required this.remote});

  @override
  Future<List<ReviewItemEntity>> getPendingReview() async {
    final data = await remote.getPendingReview();
    return data.map((e) => ReviewItemEntity(
      lessonId: e['lesson_id'] as String,
      lessonTitle: e['lesson_title'] as String,
      questionId: e['question_id'] as String,
      prompt: e['prompt'] as String,
      missedAt: DateTime.parse(e['missed_at'] as String),
    )).toList();
  }
}
