/// A restaurant as returned by the Food Atlas API.
class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.category,
    required this.description,
    required this.address,
    required this.phone,
    required this.hours,
    required this.images,
    required this.rating,
    required this.reviewCount,
    required this.lat,
    required this.lng,
    this.menuImage,
    this.zomatoUrl,
    this.swiggyUrl,
    this.businessEmail,
  });

  final String id;
  final String name;
  final String cuisine;
  final String category;
  final String description;
  final String address;
  final String phone;
  final String hours;
  final List<String> images;
  final double rating;
  final int reviewCount;
  final double lat;
  final double lng;
  final String? menuImage;
  final String? zomatoUrl;
  final String? swiggyUrl;
  final String? businessEmail;

  String? get heroImage => images.isEmpty ? null : images.first;

  factory Restaurant.fromJson(Map<String, dynamic> j) {
    return Restaurant(
      id: _str(j['id']) ?? '',
      name: _str(j['name']) ?? 'Unnamed restaurant',
      cuisine: _str(j['cuisine']) ?? '',
      category: _str(j['category']) ?? '',
      description: _str(j['description']) ?? '',
      address: _str(j['address']) ?? '',
      phone: _str(j['phone']) ?? '',
      hours: _str(j['hours']) ?? '',
      images: (j['images'] as List? ?? const [])
          .whereType<String>()
          .where((s) => s.trim().isNotEmpty)
          .toList(),
      rating: (j['rating'] as num? ?? 0).toDouble(),
      reviewCount: (j['review_count'] as num? ?? 0).toInt(),
      lat: (j['lat'] as num? ?? 0).toDouble(),
      lng: (j['lng'] as num? ?? 0).toDouble(),
      menuImage: _str(j['menu_image']),
      zomatoUrl: _str(j['zomato_url']),
      swiggyUrl: _str(j['swiggy_url']),
      businessEmail: _str(j['business_email']),
    );
  }

  /// Empty strings from the API are treated as "not set".
  static String? _str(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// One page of the restaurant list.
class RestaurantPage {
  const RestaurantPage({required this.items, required this.total});

  final List<Restaurant> items;
  final int total;
}

/// A category name with how many restaurants use it.
class CategoryCount {
  const CategoryCount({required this.name, required this.count});

  final String name;
  final int count;

  factory CategoryCount.fromJson(Map<String, dynamic> j) {
    return CategoryCount(
      name: (j['name'] as String?) ?? '',
      count: (j['count'] as num? ?? 0).toInt(),
    );
  }
}
