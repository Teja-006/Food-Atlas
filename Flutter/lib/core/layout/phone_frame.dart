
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
        // Phones: no frame, no margins, full viewport.
        if (constraints.maxWidth <= 600) {
          return SizedBox.expand(child: child);
        }

        // Desktop: centred phone preview.
        final floating = constraints.maxHeight >= 760;
        final width = maxWidth;
        final height = floating
            ? math.min(constraints.maxHeight - 48, maxHeight)
            : constraints.maxHeight;

        final media = MediaQuery.of(context);

        final dark = Theme.of(context).brightness == Brightness.dark;
        return ColoredBox(
          color: dark ? FoodColors.darkBackground : FoodColors.sand,
          child: Center(
            child: Container(
              width: width,
              height: height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: dark ? FoodColors.darkSurface : FoodColors.ivory,
                borderRadius: BorderRadius.circular(
                  floating ? 36 : 0,
                ),
                border: floating
                    ? Border.all(
                        color: dark ? FoodColors.darkLine : FoodColors.beige,
                        width: 1.5,
                      )
                    : null,
                boxShadow: floating && !dark ? FoodShadows.lifted : [],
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
