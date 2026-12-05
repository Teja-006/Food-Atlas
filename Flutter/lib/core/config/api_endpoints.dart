
/// Paths (relative to `<API_BASE_URL>/api`).
class ApiEndpoints {
  /// GET returns the profile, PUT saves it.
  static const profile = '/users/me';

  /// GET lists reviews (public), POST adds or edits yours.
  static String reviews(String restaurantId) =>
      '/restaurants/$restaurantId/reviews';

  /// GET: reviews written by the signed-in user.
  static const myReviews = '/reviews/mine';

  /// Restaurant submission endpoints.
  static const submissions = '/submissions';
}
