import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Network image with a warm placeholder while loading, when there is no URL,
/// or when the image fails. Never stretches the image; uses [fit] to crop or fit.
class RestaurantImage extends StatelessWidget {
  const RestaurantImage({super.key, this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final source = url;
    if (source == null) return const _Placeholder();

    return Image.network(
      source,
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
