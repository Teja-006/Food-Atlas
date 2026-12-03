import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Responsive shell for the whole app.
///
/// - Window no wider than [maxWidth] (phones): the app fills the screen.
/// - Wider windows (tablets, laptops): the app is centred in a phone-width
///   column. On tall windows the column floats as a rounded card with a soft
///   shadow; on short windows it fills the full height.
///
/// MediaQuery is overridden inside the frame so SafeArea, keyboard insets and
/// size checks see the phone-sized column, not the whole window.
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
        if (constraints.maxWidth <= maxWidth) {
          return child;
        }

        final floating = constraints.maxHeight >= 760;
        final height = floating
            ? math.min(constraints.maxHeight - 48, maxHeight)
            : constraints.maxHeight;
        final media = MediaQuery.of(context);

        return ColoredBox(
          color: FoodColors.sand,
          child: Center(
            child: Container(
              width: maxWidth,
              height: height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: FoodColors.ivory,
                borderRadius: BorderRadius.circular(floating ? 36 : 0),
                border: floating
                    ? Border.all(color: FoodColors.beige, width: 1.5)
                    : null,
                boxShadow: FoodShadows.lifted,
              ),
              child: MediaQuery(
                data: media.copyWith(size: Size(maxWidth, height)),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
