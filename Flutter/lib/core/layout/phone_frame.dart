import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Responsive shell for the whole app.
///
/// - Window narrower than [maxWidth]: the app fills the screen (mobile layout).
/// - Window wider than [maxWidth]: the app is centred at a phone-like width,
///   with the surrounding area drawn in the sand colour.
///
/// MediaQuery is overridden inside the frame so that SafeArea, keyboard
/// insets and any size checks see the phone-sized column, not the whole window.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.maxWidth = 430});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= maxWidth) {
          return child;
        }

        final height = constraints.maxHeight;
        final media = MediaQuery.of(context);

        return ColoredBox(
          color: FoodColors.sand,
          child: Center(
            child: SizedBox(
              width: maxWidth,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: FoodColors.ivory,
                  boxShadow: [
                    BoxShadow(
                      color: FoodColors.espresso.withOpacity(0.10),
                      blurRadius: 40,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: MediaQuery(
                  data: media.copyWith(size: Size(maxWidth, height)),
                  child: ClipRect(child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
