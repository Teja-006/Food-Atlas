import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/restaurant.dart';
import 'format.dart';
import 'signature_food_card.dart';

/// The signature layered card, rotating through [items].
/// Advances by itself every few seconds, on swipe/drag, or when a dot is tapped.
class SignatureCarousel extends StatefulWidget {
  const SignatureCarousel({super.key, required this.items, required this.onOpen});

  final List<Restaurant> items;
  final ValueChanged<Restaurant> onOpen;

  @override
  State<SignatureCarousel> createState() => _SignatureCarouselState();
}

class _SignatureCarouselState extends State<SignatureCarousel> {
  int _index = 0;
  int _direction = 1;
  Timer? _timer;

  int get _count => widget.items.length;

  @override
  void initState() {
    super.initState();
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant SignatureCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= _count) _index = 0;
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_count < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _step(1));
  }

  void _step(int delta) {
    if (!mounted || _count < 2) return;
    setState(() {
      _direction = delta;
      _index = (_index + delta + _count) % _count;
    });
  }

  void _jumpTo(int target) {
    if (target == _index) return;
    setState(() {
      _direction = target > _index ? 1 : -1;
      _index = target;
    });
    _restartTimer();
  }

  void _onDragEnd(DragEndDetails details) {
    final v = details.primaryVelocity ?? 0;
    if (v < -150) {
      _step(1);
      _restartTimer();
    } else if (v > 150) {
      _step(-1);
      _restartTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final r = widget.items[_index];
    final prev = widget.items[(_index - 1 + _count) % _count];
    final next = widget.items[(_index + 1) % _count];

    return Column(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: _onDragEnd,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0.18 * _direction, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: SignatureFoodCard(
              key: ValueKey(r.id),
              name: r.name,
              location: joinDistinct([r.address, r.cuisine]),
              rating: r.rating,
              imageUrl: r.heroImage,
              backImageUrls: [prev.heroImage, next.heroImage],
              onTap: () => widget.onOpen(r),
            ),
          ),
        ),
        if (_count > 1) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _count; i++)
                GestureDetector(
                  onTap: () => _jumpTo(i),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: i == _index ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _index
                          ? (dark ? FoodColors.darkAccent : FoodColors.brown)
                          : (dark ? FoodColors.darkLine : FoodColors.beige),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
