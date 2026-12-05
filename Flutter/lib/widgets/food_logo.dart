
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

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
            child: Icon(
              Icons.restaurant,
              size: size * 0.34,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class FoodLogo extends StatelessWidget {
  const FoodLogo({
    super.key,
    this.size = 52,
    this.showTagline = false,
    this.showPin = true,
  });

  final double size;
  final bool showTagline;
  final bool showPin;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showPin) ...[
          FoodPin(size: size),
          const SizedBox(height: 2),
        ],
        Text(
          'Food Atlas',
          textAlign: TextAlign.center,
          style: displayFont(
            size: size * 0.72,
            weight: FontWeight.w800,
          ).copyWith(
            color: FoodColors.espresso,
            letterSpacing: 0.2,
            height: 1.05,
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 8),
          Text(
            'DISCOVER  •  DINE  •  SHARE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size * 0.19,
              letterSpacing: 2.2,
              color: FoodColors.espresso,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class FoodWordmark extends StatelessWidget {
  const FoodWordmark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FoodPin(size: size),
        const SizedBox(width: 7),
        Text(
          'Food Atlas',
          style: displayFont(
            size: size * 0.72,
            weight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
