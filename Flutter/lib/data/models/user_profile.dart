
/// Editable profile fields shown on the Edit Profile page.
class UserProfile {
  const UserProfile({
    this.fullName = '',
    this.username = '',
    this.phone = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.city = '',
    this.neighbourhood = '',
    this.photoUrl = '',
    this.photoPublicId = '',
    this.notifyNearby = true,
    this.notifyWeekly = false,
  });

  final String fullName;
  final String username;
  final String phone;
  final String dateOfBirth;
  final String gender;
  final String city;
  final String neighbourhood;
  final String photoUrl;

  /// Cloudinary public ID for deleting the previous profile picture.
  final String photoPublicId;

  final bool notifyNearby;
  final bool notifyWeekly;

  UserProfile copyWith({
    String? fullName,
    String? username,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? city,
    String? neighbourhood,
    String? photoUrl,
    String? photoPublicId,
    bool? notifyNearby,
    bool? notifyWeekly,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      city: city ?? this.city,
      neighbourhood: neighbourhood ?? this.neighbourhood,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPublicId: photoPublicId ?? this.photoPublicId,
      notifyNearby: notifyNearby ?? this.notifyNearby,
      notifyWeekly: notifyWeekly ?? this.notifyWeekly,
    );
  }

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'username': username,
        'phone': phone,
        'date_of_birth': dateOfBirth,
        'gender': gender,
        'city': city,
        'neighbourhood': neighbourhood,
        'photo_url': photoUrl,
        'photo_public_id': photoPublicId,
        'notify_nearby': notifyNearby,
        'notify_weekly': notifyWeekly,
      };

  factory UserProfile.fromJson(Map<String, dynamic> raw) {
    var j = raw;

    for (final key in const ['profile', 'user']) {
      if (j[key] is Map<String, dynamic>) {
        j = j[key] as Map<String, dynamic>;
      }
    }

    final notifications =
        j['notifications'] is Map ? j['notifications'] as Map : const {};

    String s(List<String> keys) {
      for (final k in keys) {
        final v = j[k];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
      return '';
    }

    bool b(List<String> keys, Object? nested, bool fallback) {
      for (final k in keys) {
        if (j[k] is bool) return j[k] as bool;
      }
      return nested is bool ? nested : fallback;
    }

    return UserProfile(
      fullName: s(['full_name', 'name', 'display_name']),
      username: s(['username']),
      phone: s(['phone', 'phone_number']),
      dateOfBirth: s(['date_of_birth', 'dob', 'birth_date']),
      gender: s(['gender']),
      city: s(['city']),
      neighbourhood: s(['neighbourhood', 'neighborhood']),
      photoUrl: s(['photo_url', 'photoURL', 'avatar_url']),
      photoPublicId: s(['photo_public_id']),
      notifyNearby: b(['notify_nearby'], notifications['nearby'], true),
      notifyWeekly: b(['notify_weekly'], notifications['weekly'], false),
    );
  }

  UserProfile overlay(UserProfile other) {
    String pick(String mine, String theirs) =>
        theirs.isNotEmpty ? theirs : mine;

    return UserProfile(
      fullName: pick(fullName, other.fullName),
      username: pick(username, other.username),
      phone: pick(phone, other.phone),
      dateOfBirth: pick(dateOfBirth, other.dateOfBirth),
      gender: pick(gender, other.gender),
      city: pick(city, other.city),
      neighbourhood: pick(neighbourhood, other.neighbourhood),
      photoUrl: pick(photoUrl, other.photoUrl),
      photoPublicId: pick(photoPublicId, other.photoPublicId),
      notifyNearby: other.notifyNearby,
      notifyWeekly: other.notifyWeekly,
    );
  }
}
