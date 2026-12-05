/// A place the user submitted, with its review status.
/// Matches the backend's `user_view`: status is pending | approved | rejected | withdrawn.
class Submission {
  const Submission({
    required this.id,
    required this.name,
    required this.status,
    this.address = '',
    this.cuisine = '',
    this.reason,
    this.restaurantId,
    this.submittedAt,
  });

  final String id;
  final String name;
  final String status;
  final String address;
  final String cuisine;

  /// Why it was rejected (only when status is rejected).
  final String? reason;

  /// The live restaurant (only when approved).
  final String? restaurantId;
  final DateTime? submittedAt;

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';

  factory Submission.fromJson(Map<String, dynamic> j) {
    final data = j['data'] is Map<String, dynamic> ? j['data'] as Map<String, dynamic> : const {};
    final submitted = j['submitted_at'];
    return Submission(
      id: j['id']?.toString() ?? '',
      name: j['name'] as String? ?? 'Unnamed restaurant',
      status: j['status'] as String? ?? 'pending',
      address: data['address'] as String? ?? '',
      cuisine: data['cuisine'] as String? ?? '',
      reason: j['reason'] as String?,
      restaurantId: j['restaurant_id']?.toString(),
      submittedAt: submitted is String ? DateTime.tryParse(submitted) : null,
    );
  }
}
