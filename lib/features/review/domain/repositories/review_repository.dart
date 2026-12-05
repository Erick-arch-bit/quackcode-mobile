/// Repository de repaso (interfaz de dominio).
import '../entities/review_item_entity.dart';

abstract class ReviewRepository {
  Future<List<ReviewItemEntity>> getPendingReview();
}
