import '../core/api/api_client.dart';
import '../core/config/api_endpoints.dart';
import 'models/user_profile.dart';

class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  Future<UserProfile> fetch() async {
    final data = await _api.get(ApiEndpoints.profile);
    if (data is Map<String, dynamic>) return UserProfile.fromJson(data);
    return const UserProfile();
  }

  Future<void> update(UserProfile profile) async {
    await _api.put(ApiEndpoints.profile, body: profile.toJson());
  }
}
