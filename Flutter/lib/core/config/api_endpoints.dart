/// Paths (relative to `<API_BASE_URL>/api`) for the features added in the redesign.
///
/// The existing restaurant and saved-places paths live in `RestaurantRepository`.
/// The two below are NOT confirmed against your FastAPI routes. If your backend
/// uses different paths, change them here and nothing else needs to move.
class ApiEndpoints {
  /// GET returns the profile, PUT saves it.
  static const profile = '/users/me/profile';

  /// GET lists reviews, POST adds one: body `{ "rating": 1-5, "comment": "..." }`.
  static String reviews(String restaurantId) => '/restaurants/$restaurantId/reviews';
}
