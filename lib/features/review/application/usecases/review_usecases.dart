/// Use case de repaso.
import '../../domain/entities/review_item_entity.dart';
import '../../domain/repositories/review_repository.dart';

class GetReviewUseCase {
  final ReviewRepository repository;
  GetReviewUseCase(this.repository);
  Future<List<ReviewItemEntity>> call() => repository.getPendingReview();
}
