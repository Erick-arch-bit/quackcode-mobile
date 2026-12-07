/// Datasource remoto de repaso.
import '../../../../core/clients/learning_client.dart';

class ReviewRemoteDataSource {
  final LearningClient client;
  ReviewRemoteDataSource({required this.client});

  Future<List<dynamic>> getPendingReview() async {
    final page = await client.getReview();
    return page['items'] as List<dynamic>? ?? const [];
  }
}
