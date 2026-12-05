/// One written review. Matches the backend: id, user_name, rating, comment,
/// created_at, updated_at and `mine` (true when written by the signed-in user).
class Review {
  const Review({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    this.createdAt,
    this.mine = false,
  });

  final String id;
  final String userName;
  final int rating;
  final String comment;
  final DateTime? createdAt;
  final bool mine;

  factory Review.fromJson(Map<String, dynamic> j) {
    final name = (j['user_name'] as String?)?.trim() ?? '';
    final created = j['created_at'];
    final rating = ((j['rating'] as num?) ?? 0).round();
    return Review(
      id: j['id']?.toString() ?? '',
      userName: name.isEmpty ? 'Food Atlas member' : name,
      rating: rating < 0 ? 0 : (rating > 5 ? 5 : rating),
      comment: (j['comment'] as String?)?.trim() ?? '',
      createdAt: created is String ? DateTime.tryParse(created) : null,
      mine: j['mine'] == true,
    );
  }
}

class ReviewPage {
  const ReviewPage({required this.items, required this.total});

  final List<Review> items;
  final int total;
}
