import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/restaurant.dart';
import 'format.dart';
import 'restaurant_image.dart';
import 'save_button.dart';
import 'soft_card.dart';

/// List row: photo, name, rating, cuisine and a bookmark.
/// Pass [trailing] to replace the default bookmark button.
class RestaurantTile extends StatelessWidget {
  const RestaurantTile({
    super.key,
    required this.restaurant,
    required this.onTap,
    this.trailing,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final subtitle = joinDistinct([r.cuisine, r.category]);

    return SoftCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 74,
              height: 74,
              child: RestaurantImage(url: r.heroImage),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                RatingLine(rating: r.rating, reviewCount: r.reviewCount),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: FoodColors.mute, fontSize: 12.5),
                  ),
                ],
              ],
            ),
          ),
          trailing ?? SaveButton(restaurant: r),
        ],
      ),
    );
  }
}

/// "★ 4.8 (12.4K)" or "No ratings yet".
class RatingLine extends StatelessWidget {
  const RatingLine({super.key, required this.rating, required this.reviewCount});

  final double rating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    if (rating <= 0) {
      return const Text(
        'No ratings yet',
        style: TextStyle(color: FoodColors.mute, fontSize: 12.5),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 16, color: FoodColors.caramel),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
        ),
        if (reviewCount > 0) ...[
          const SizedBox(width: 5),
          Text(
            '(${compactCount(reviewCount)})',
            style: const TextStyle(color: FoodColors.mute, fontSize: 12.5),
          ),
        ],
      ],
    );
  }
}
