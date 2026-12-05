import '../core/api/api_client.dart';
import '../core/config/api_endpoints.dart';
import 'models/review.dart';

class ReviewRepository {
  ReviewRepository(this._api);

  final ApiClient _api;

  Future<ReviewPage> list(String restaurantId) async {
    final data = await _api.get(ApiEndpoints.reviews(restaurantId));
    final rawItems = data is Map<String, dynamic> ? (data['items'] as List? ?? const []) : const [];
    final items = rawItems.whereType<Map<String, dynamic>>().map(Review.fromJson).toList();
    final total = data is Map<String, dynamic>
        ? ((data['total'] as num?) ?? items.length).toInt()
        : items.length;
    return ReviewPage(items: items, total: total);
  }

  /// Adds your review, or edits it if you already wrote one.
  Future<void> save(String restaurantId, {required int rating, required String comment}) async {
    await _api.post(ApiEndpoints.reviews(restaurantId), body: {'rating': rating, 'comment': comment});
    _api.clearCache(); // restaurant ratings changed
  }

  Future<void> deleteMine(String restaurantId) async {
    await _api.delete('${ApiEndpoints.reviews(restaurantId)}/mine');
    _api.clearCache();
  }

  /// How many reviews the signed-in user has written.
  Future<int> countMine() async {
    final data = await _api.get(ApiEndpoints.myReviews);
    return data is Map<String, dynamic> ? ((data['total'] as num?) ?? 0).toInt() : 0;
  }
}
