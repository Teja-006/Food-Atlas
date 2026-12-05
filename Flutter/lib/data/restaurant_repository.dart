import '../core/api/api_client.dart';
import 'models/restaurant.dart';
import 'models/submission.dart';

class RestaurantRepository {
  RestaurantRepository(this._api);

  final ApiClient _api;

  /// Cached cuisine list, so every screen shares one request.
  Future<List<CategoryCount>>? _categoriesCache;

  /// Restaurant search. Use [lat]/[lng]/[radiusKm] for a circle, or [bbox]
  /// ("west,south,east,north") for the visible part of a map.
  Future<RestaurantPage> search({
    String? query,
    String? category,
    String sort = 'rating',
    int skip = 0,
    int limit = 20,
    double? lat,
    double? lng,
    double? radiusKm,
    String? bbox,
  }) async {
    final data = await _api.get(
      '/restaurants',
      query: {
        'q': query,
        'category': category,
        'sort': sort,
        'skip': '$skip',
        'limit': '$limit',
        'lat': lat?.toString(),
        'lng': lng?.toString(),
        'radius_km': radiusKm?.toString(),
        'bbox': bbox,
      },
    ) as Map<String, dynamic>;

    final items = (data['items'] as List? ?? const [])
        .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
        .toList();
    return RestaurantPage(items: items, total: (data['total'] as num? ?? 0).toInt());
  }

  /// Cuisine list. Requested once and reused by every screen.
  Future<List<CategoryCount>> categories() {
    final cached = _categoriesCache;
    if (cached != null) return cached;

    final future = _fetchCategories();
    _categoriesCache = future;
    // If the request fails, forget the cache so the next call tries again.
    future.then((_) {}, onError: (_) {
      _categoriesCache = null;
    });
    return future;
  }

  /// Call after a new cuisine has been approved, so the list is fetched again.
  void refreshCategories() {
    _categoriesCache = null;
  }

  Future<List<CategoryCount>> _fetchCategories() async {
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

  /// Sends a restaurant for admin review (requires login and a verified email).
  Future<void> createSubmission(Map<String, dynamic> body) async {
    await _api.post('/submissions', body: body);
  }

  /// The signed-in user's own submissions, any status.
  Future<List<Submission>> mySubmissions() async {
    final data = await _api.get('/submissions/mine');
    final list = data is Map
        ? (data['items'] as List? ?? const [])
        : (data as List? ?? const []);
    return list
        .map((e) => Submission.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
