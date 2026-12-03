import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'soft_card.dart';

/// Friendly panel for features whose backend support is not connected yet.
class NoticePanel extends StatelessWidget {
  const NoticePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tag = 'Coming soon',
  });

  final IconData icon;
  final String title;
  final String message;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: FoodColors.sand,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: FoodColors.brown, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ),
                    if (tag != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: FoodColors.caramel.o(0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tag!,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: FoodColors.brown,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(color: FoodColors.mute, height: 1.45, fontSize: 13.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows a short floating message.
void showFoodSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
