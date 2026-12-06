import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'restaurant_image.dart';

/// Signature Food Atlas card: a full-bleed photo card with two partly visible
/// cards fanned out behind it, a rating chip, name, location and an action.
class SignatureFoodCard extends StatelessWidget {
  const SignatureFoodCard({
    super.key,
    required this.name,
    required this.location,
    required this.rating,
    this.imageAsset,
    this.imageUrl,
    this.backImageUrls = const [],
    this.tilted = false,
    this.onTap,
  });

  final String name;
  final String location;
  final double rating;
  final String? imageAsset;
  final String? imageUrl;

  /// Photos for the two cards behind (left, right). Warm placeholders are used when absent.
  final List<String?> backImageUrls;

  /// Rotates the whole stack slightly (used on onboarding).
  final bool tilted;
  final VoidCallback? onTap;

  static const double _frontW = 258;
  static const double _frontH = 212;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final stack = SizedBox(
      height: 272,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: const Offset(-96, 16),
            child: Transform.rotate(angle: -0.14, child: _backCard(0)),
          ),
          Transform.translate(
            offset: const Offset(96, 16),
            child: Transform.rotate(angle: 0.14, child: _backCard(1)),
          ),
          _frontCard(dark),
        ],
      ),
    );
    if (!tilted) return stack;
    return Transform.rotate(angle: -0.09, child: stack);
  }

  Widget _backCard(int index) {
    final url = index < backImageUrls.length ? backImageUrls[index] : null;
    return Container(
      width: 190,
      height: 178,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: FoodShadows.soft,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          url != null ? RestaurantImage(url: url) : _warmPlaceholder(index),
          ColoredBox(color: FoodColors.espresso.o(0.28)),
        ],
      ),
    );
  }

  Widget _warmPlaceholder(int index) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: index == 0
              ? const [Color(0xFFC98E4E), Color(0xFF6B3E1C)]
              : const [Color(0xFFB8733A), Color(0xFF4A2A14)],
        ),
      ),
    );
  }

  Widget _frontCard(bool dark) {
    return MouseRegion(
      cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: _frontW,
          height: _frontH,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: FoodShadows.lifted,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _image(dark),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.4, 1],
                    colors: [Colors.transparent, FoodColors.espresso.o(0.88)],
                  ),
                ),
              ),
              Positioned(top: 12, left: 12, child: _ratingChip(dark)),
              Positioned(
                left: 16,
                right: 66,
                bottom: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayFont(size: 21, weight: FontWeight.w700, color: Colors.white),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: Colors.white.o(0.85)),
                    ),
                  ],
                ),
              ),
              const Positioned(
                right: 14,
                bottom: 14,
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.arrow_forward, size: 19, color: FoodColors.espresso),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _image(bool dark) {
    if (imageUrl != null) return RestaurantImage(url: imageUrl);
    if (imageAsset != null) {
      return Image.asset(imageAsset!, fit: BoxFit.cover);
    }
    // Warm placeholder until a real photo is available.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF383838), Color(0xFF171717)]
              : const [Color(0xFFD9A05B), Color(0xFF6B3E1C)],
        ),
      ),
      child: Center(
        child: Icon(Icons.rice_bowl_outlined, size: 72, color: Colors.white.o(0.6)),
      ),
    );
  }

  Widget _ratingChip(bool dark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.o(0.94),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 16, color: FoodColors.caramel),
          const SizedBox(width: 4),
          Text(
            rating > 0 ? rating.toStringAsFixed(1) : 'New',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
