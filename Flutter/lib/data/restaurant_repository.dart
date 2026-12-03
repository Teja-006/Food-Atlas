import '../core/api/api_client.dart';
import 'models/restaurant.dart';

class RestaurantRepository {
  RestaurantRepository(this._api);

  final ApiClient _api;

  Future<RestaurantPage> search({
    String? query,
    String? category,
    String sort = 'rating',
    int skip = 0,
    int limit = 20,
  }) async {
    final data = await _api.get(
      '/restaurants',
      query: {
        'q': query,
        'category': category,
        'sort': sort,
        'skip': '$skip',
        'limit': '$limit',
      },
    ) as Map<String, dynamic>;

    final items = (data['items'] as List? ?? const [])
        .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
        .toList();
    return RestaurantPage(items: items, total: (data['total'] as num? ?? 0).toInt());
  }

  Future<List<CategoryCount>> categories() async {
    final data = await _api.get('/restaurants/categories') as List? ?? const [];
    return data
        .map((e) => CategoryCount.fromJson(e as Map<String, dynamic>))
        .where((c) => c.name.isNotEmpty)
        .toList();
  }

  Future<Restaurant> getRestaurant(String id) async {
    final data = await _api.get('/restaurants/$id') as Map<String, dynamic>;
    return Restaurant.fromJson(data);
  }

  /// Saved places for the signed-in user (requires login).
  Future<List<Restaurant>> savedPlaces() async {
    final data = await _api.get('/users/me/places') as Map<String, dynamic>? ?? {};
    return (data['items'] as List? ?? const [])
        .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> setSaved(String id, {required bool saved}) async {
    final path = '/users/me/places/$id';
    if (saved) {
      await _api.put(path);
    } else {
      await _api.delete(path);
    }
  }
}
