import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Food Atlas mark: a map pin with a fork-and-knife motif, plus wordmark.
class FoodLogo extends StatelessWidget {
  const FoodLogo({super.key, this.size = 52, this.showTagline = false});

  final double size;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size * 1.2,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: Icon(Icons.location_on, size: size, color: FoodColors.brown),
              ),
              Positioned(
                top: size * 0.2,
                left: 0,
                right: 0,
                child: Icon(Icons.restaurant, size: size * 0.38, color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text('Food Atlas', style: displayFont(size: size * 0.5, weight: FontWeight.w700)),
        if (showTagline) ...[
          const SizedBox(height: 6),
          const Text(
            'DISCOVER  •  DINE  •  SHARE',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 2.5,
              color: FoodColors.mute,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
