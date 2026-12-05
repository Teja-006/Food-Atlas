import '../core/api/api_client.dart';
import '../core/config/api_endpoints.dart';
import 'models/submission.dart';

/// Submitting places for review, listing your submissions, and withdrawing one.
class SubmissionRepository {
  SubmissionRepository(this._api);

  final ApiClient _api;

  Future<List<Submission>> mine() async {
    final data = await _api.get('${ApiEndpoints.submissions}/mine');
    final items = data is Map<String, dynamic> ? (data['items'] as List? ?? const []) : const [];
    return items.whereType<Map<String, dynamic>>().map(Submission.fromJson).toList();
  }

  /// Sends a place for review. Returns the server's confirmation message.
  Future<String> submit(Map<String, dynamic> body) async {
    final data = await _api.post(ApiEndpoints.submissions, body: body);
    final message = data is Map<String, dynamic> ? data['message'] as String? : null;
    return message ?? 'Thanks! Your place was sent for review.';
  }

  Future<void> withdraw(String id) async {
    await _api.delete('${ApiEndpoints.submissions}/$id');
  }
}
