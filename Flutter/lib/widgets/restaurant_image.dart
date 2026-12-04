import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Cloudinary photos are served at a size that fits the card (and compressed),
/// instead of the full-size original. Other URLs are used as they are.
String optimizedImageUrl(String url, {int width = 600}) {
  const marker = '/image/upload/';
  if (!url.contains('res.cloudinary.com') || !url.contains(marker)) return url;
  if (url.contains('${marker}w_')) return url; // already transformed
  return url.replaceFirst(marker, '${marker}w_$width,c_limit,q_auto,f_auto/');
}

/// Network image with a warm placeholder while loading, when there is no URL,
/// or when the image fails. Uses [fit] to crop or fit; never stretches.
class RestaurantImage extends StatelessWidget {
  const RestaurantImage({super.key, this.url, this.fit = BoxFit.cover, this.width = 600});

  final String? url;
  final BoxFit fit;
  final int width;

  @override
  Widget build(BuildContext context) {
    final source = url;
    if (source == null) return const _Placeholder();

    return Image.network(
      optimizedImageUrl(source, width: width),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _Placeholder(),
      errorBuilder: (context, error, stack) => const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FoodColors.beige, FoodColors.sand],
        ),
      ),
      child: const Center(
        child: Icon(Icons.restaurant, color: FoodColors.caramel, size: 32),
      ),
    );
  }
}
