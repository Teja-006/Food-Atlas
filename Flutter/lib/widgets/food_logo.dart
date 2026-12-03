import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Map-pin mark with a fork-and-knife motif.
class FoodPin extends StatelessWidget {
  const FoodPin({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.location_on, size: size, color: FoodColors.brown),
          Positioned(
            top: size * 0.17,
            child: Icon(Icons.restaurant, size: size * 0.34, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Stacked logo: pin, wordmark and an optional letter-spaced tagline.
class FoodLogo extends StatelessWidget {
  const FoodLogo({super.key, this.size = 52, this.showTagline = false});

  final double size;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FoodPin(size: size),
        const SizedBox(height: 2),
        Text('Food Atlas', style: displayFont(size: size * 0.62, weight: FontWeight.w700)),
        if (showTagline) ...[
          const SizedBox(height: 8),
          const Text(
            'DISCOVER  •  DINE  •  SHARE',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 3,
              color: FoodColors.espresso,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

/// Horizontal logo for app bars: pin + "Food Atlas".
class FoodWordmark extends StatelessWidget {
  const FoodWordmark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FoodPin(size: size),
        const SizedBox(width: 6),
        Text('Food Atlas', style: displayFont(size: size * 0.72, weight: FontWeight.w700)),
      ],
    );
  }
}
