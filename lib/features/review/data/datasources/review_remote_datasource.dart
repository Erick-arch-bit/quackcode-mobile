/// Datasource remoto de repaso.
import '../../../../core/clients/learning_client.dart';

class ReviewRemoteDataSource {
  final LearningClient client;
  ReviewRemoteDataSource({required this.client});

  Future<List<dynamic>> getPendingReview() async {
    return client.getReview() as Future<List<dynamic>>;
  }
}
