/// A restaurant the user submitted, with its review status.
class Submission {
  const Submission({
    required this.id,
    required this.name,
    required this.address,
    required this.status,
  });

  final String id;
  final String name;
  final String address;
  final String status; // pending | approved | rejected | withdrawn

  factory Submission.fromJson(Map<String, dynamic> j) {
    return Submission(
      id: j['id']?.toString() ?? '',
      name: j['name'] as String? ?? 'Unnamed restaurant',
      address: j['address'] as String? ?? '',
      status: j['status'] as String? ?? 'pending',
    );
  }
}
