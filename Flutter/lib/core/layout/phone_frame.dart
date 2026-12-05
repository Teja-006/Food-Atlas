
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    super.key,
    required this.child,
    this.maxWidth = 430,
    this.maxHeight = 920,
  });

  final Widget child;
  final double maxWidth;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Phones: use the complete available browser viewport.
        if (constraints.maxWidth <= maxWidth) {
          return SizedBox.expand(child: child);
        }

        // Desktop: retain the centred phone preview.
        final floating = constraints.maxHeight >= 760;
        final width = maxWidth;
        final height = floating
            ? math.min(constraints.maxHeight - 48, maxHeight)
            : constraints.maxHeight;

        final media = MediaQuery.of(context);

        return ColoredBox(
          color: FoodColors.sand,
          child: Center(
            child: Container(
              width: width,
              height: height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: FoodColors.ivory,
                borderRadius: BorderRadius.circular(
                  floating ? 36 : 0,
                ),
                border: floating
                    ? Border.all(
                        color: FoodColors.beige,
                        width: 1.5,
                      )
                    : null,
                boxShadow: floating ? FoodShadows.lifted : [],
              ),
              child: MediaQuery(
                data: media.copyWith(
                  size: Size(width, height),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
