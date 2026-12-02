import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'restaurant_image.dart';

/// Signature Food Atlas card: a large foreground card with two partly
/// visible cards behind it, a rating chip, name, location and an action.
class SignatureFoodCard extends StatelessWidget {
  const SignatureFoodCard({
    super.key,
    required this.name,
    required this.location,
    required this.rating,
    this.imageAsset,
    this.imageUrl,
    this.onTap,
  });

  final String name;
  final String location;
  final double rating;
  final String? imageAsset;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(-40, 18),
            child: Transform.rotate(angle: -0.12, child: _backCard(0.7)),
          ),
          Transform.translate(
            offset: const Offset(40, 18),
            child: Transform.rotate(angle: 0.12, child: _backCard(0.7)),
          ),
          _frontCard(context),
        ],
      ),
    );
  }

  Widget _backCard(double opacity) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 210,
        height: 240,
        decoration: BoxDecoration(
          color: FoodColors.beige,
          borderRadius: BorderRadius.circular(26),
        ),
      ),
    );
  }

  Widget _frontCard(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 262,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: FoodColors.line),
          boxShadow: [
            BoxShadow(
              color: FoodColors.espresso.withOpacity(0.12),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 180,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _image(),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _ratingChip(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: displayFont(size: 20, weight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                            location,
                            style: const TextStyle(fontSize: 13, color: FoodColors.mute),
                          ),
                        ],
                      ),
                    ),
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: FoodColors.brown,
                      child: Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _image() {
    if (imageUrl != null) {
      return RestaurantImage(url: imageUrl);
    }
    if (imageAsset != null) {
      return Image.asset(imageAsset!, fit: BoxFit.cover);
    }
    // Placeholder until the real photo is supplied.
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB8733A), Color(0xFF4A2A14)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.rice_bowl_outlined, size: 64, color: Colors.white70),
      ),
    );
  }

  Widget _ratingChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 16, color: FoodColors.caramel),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
