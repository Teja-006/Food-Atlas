import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/restaurant.dart';
import 'restaurant_image.dart';

class RestaurantTile extends StatelessWidget {
  const RestaurantTile({super.key, required this.restaurant, required this.onTap});

  final Restaurant restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final subtitle = [r.cuisine, r.address].where((s) => s.isNotEmpty).join('  •  ');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FoodColors.line),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: RestaurantImage(url: r.heroImage),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      r.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayFont(size: 18, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    _RatingLine(rating: r.rating, reviewCount: r.reviewCount),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: FoodColors.mute, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: FoodColors.mute),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.rating, required this.reviewCount});

  final double rating;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    if (rating <= 0) {
      return const Text('No ratings yet', style: TextStyle(color: FoodColors.mute, fontSize: 13));
    }
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 16, color: FoodColors.caramel),
        const SizedBox(width: 3),
        Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        if (reviewCount > 0) ...[
          const SizedBox(width: 6),
          Text('($reviewCount)', style: const TextStyle(color: FoodColors.mute, fontSize: 13)),
        ],
      ],
    );
  }
}
