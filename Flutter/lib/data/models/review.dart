/// One written review. Parsing is tolerant of a few alternative key names.
class Review {
  const Review({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  final String id;
  final String userName;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  factory Review.fromJson(Map<String, dynamic> j) {
    String s(List<String> keys) {
      for (final k in keys) {
        final v = j[k];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
      return '';
    }

    final created = s(['created_at', 'createdAt', 'date']);
    return Review(
      id: s(['id', '_id']),
      userName: s(['user_name', 'author', 'name', 'username']).isEmpty
          ? 'Food Atlas member'
          : s(['user_name', 'author', 'name', 'username']),
      rating: (((j['rating'] as num?) ?? 0).round().clamp(0, 5) as num).toInt(),
      comment: s(['comment', 'text', 'body', 'review']),
      createdAt: created.isEmpty ? null : DateTime.tryParse(created),
    );
  }
}

class ReviewPage {
  const ReviewPage({required this.items, required this.total});

  final List<Review> items;
  final int total;
}
