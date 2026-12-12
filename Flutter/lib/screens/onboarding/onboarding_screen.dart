
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/charminar_art.dart';
import '../../widgets/food_logo.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/page_dots.dart';
import '../../widgets/signature_food_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pageCount = 3;
  static const _autoScrollDuration = Duration(seconds: 5);

  final _controller = PageController();

  Timer? _autoScrollTimer;

  int _page = 0;

  /// Real top-rated restaurants for the illustration on screen 2.
  late final Future<List<Restaurant>> _topSpots =
      _loadTopSpots();

  Future<List<Restaurant>> _loadTopSpots() async {
    try {
      final page = await restaurantRepository.search(
        sort: 'rating',
        limit: 3,
      );
      return page.items;
    } catch (_) {
      return const [];
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduleAutoScroll();
    });
  }

  /// Automatically moves to the next page.
  /// Page 3 loops back to Page 1.
  void _scheduleAutoScroll() {
    _autoScrollTimer?.cancel();

    if (!mounted) return;

    _autoScrollTimer = Timer(
      _autoScrollDuration,
      () {
        if (!mounted || !_controller.hasClients) return;

        final nextPage = (_page + 1) % _pageCount;

        _controller.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      },
    );
  }

  /// Called after automatic or manual page changes.
  void _onPageChanged(int index) {
    if (!mounted) return;

    setState(() {
      _page = index;
    });

    // Restart the five-second timer from the new page.
    _scheduleAutoScroll();
  }

  /// Manually navigate using the buttons.
  void _goTo(int page) {
    _autoScrollTimer?.cancel();

    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  void _finish() {
    _autoScrollTimer?.cancel();

    appSettings.markOnboardingSeen();

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.signIn,
    );
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pageCount - 1;

    return Scaffold(
      backgroundColor: context.foodBackground,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.foodIsDark
                ? [
                    const Color(0xFF1C1715),
                    FoodColors.darkBackground,
                  ]
                : [
                    const Color(0xFFFFF6E8),
                    FoodColors.ivory,
                  ],
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: true,
          child: Column(
            children: [
              SizedBox(
                height: 0,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _page > 0 ? 1 : 0,
                      child: TextButton(
                        onPressed: _page > 0 ? _finish : null,
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            color: context.foodPrimaryLight,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: _onPageChanged,
                  children: [
                    _OnboardingPage(
                      illustration: const _HyderabadIllustration(),
                      title: 'Explore Hyderabad\nThrough Food.',
                      body:
                          'Find restaurants, hidden gems, and local favourites across the city.',
                    ),
                    _OnboardingPage(
                      illustration: _TopSpotsIllustration(
                        spots: _topSpots,
                      ),
                      title: 'Discover\nTop Food Spots.',
                      body:
                          'From iconic restaurants to underrated local gems, find your next favourite meal.',
                    ),
                    const _OnboardingPage(
                      illustration: _FoodMapIllustration(),
                      title: 'Make It\nYour Food Map.',
                      body:
                          'Find places on the map, add new spots, and share your food discoveries.',
                    ),
                  ],
                ),
              ),

              PageDots(
                count: _pageCount,
                index: _page,
              ),

              const SizedBox(height: 22),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  0,
                  24,
                  26,
                ),
                child: _page == 0
                    ? FoodButton(
                        label: 'Get Started',
                        icon: Icons.arrow_forward,
                        onPressed: _finish,
                      )
                    : Row(
                        children: [
                          Material(
                            color: context.foodSoftSurface,
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: 'Back',
                              onPressed: () => _goTo(_page - 1),
                              icon: const Icon(Icons.arrow_back),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: FoodButton(
                              label: isLast
                                  ? 'Get Started'
                                  : 'Next',
                              icon: Icons.arrow_forward,
                              onPressed: isLast
                                  ? _finish
                                  : () => _goTo(_page + 1),
                            ),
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
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.illustration,
    required this.title,
    required this.body,
    this.topSlot,
  });

  final Widget illustration;
  final String title;
  final String body;
  final Widget? topSlot;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (topSlot != null) topSlot!,
        Expanded(
          child: SizedBox.expand(
            child: illustration,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: displayFont(
                  size: 31,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: context.foodMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
      ],
    );
  }
}

class _HyderabadIllustration extends StatelessWidget {
  const _HyderabadIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.62, 1],
            colors: [
              Colors.white,
              Colors.transparent,
            ],
          ).createShader(rect),
          child: const CharminarArt(),
        ),

        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 190,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    (context.foodIsDark
                            ? FoodColors.darkBackground
                            : FoodColors.ivory)
                        .withOpacity(0.35),
                    (context.foodIsDark
                            ? FoodColors.darkBackground
                            : FoodColors.ivory)
                        .withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned(
          top: 20,
          left: 0,
          right: 0,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Food Atlas',
                  textAlign: TextAlign.center,
                  style: displayFont(
                    size: 46,
                    weight: FontWeight.w800,
                  ).copyWith(
                    color: FoodColors.espresso,
                    letterSpacing: 0.3,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 5),
                Transform.translate(
                  offset: const Offset(8, -4),
                  child: const Text(
                    'DISCOVER  •  DINE  •  SHARE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      letterSpacing: 2.5,
                      color: FoodColors.espresso,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopSpotsIllustration extends StatelessWidget {
  const _TopSpotsIllustration({
    required this.spots,
  });

  final Future<List<Restaurant>> spots;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FutureBuilder<List<Restaurant>>(
        future: spots,
        builder: (context, snapshot) {
          final items = snapshot.data ?? const <Restaurant>[];

          if (items.isEmpty) {
            return const SignatureFoodCard(
              name: 'Paradise Biryani',
              location: 'Secunderabad  •  Biryani',
              rating: 4.8,
              tilted: true,
            );
          }

          final top = items.first;

          return SignatureFoodCard(
            name: top.name,
            location: [
              top.address,
              top.cuisine,
            ].where((s) => s.isNotEmpty).join('  •  '),
            rating: top.rating,
            imageUrl: top.heroImage,
            backImageUrls: [
              for (final r in items.skip(1))
                if (r.heroImage != null) r.heroImage!,
            ],
            tilted: true,
          );
        },
      ),
    );
  }
}

class _FoodMapIllustration extends StatelessWidget {
  const _FoodMapIllustration();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 310,
        height: 290,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Transform.rotate(
              angle: -0.12,
              child: Container(
                width: 230,
                height: 210,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: context.foodSoftSurface,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: context.foodBorder,
                  ),
                  boxShadow: FoodShadows.soft,
                ),
                child: const _LiveMapPreview(),
              ),
            ),
            const Positioned(
              top: 22,
              right: 62,
              child: FoodPin(size: 52),
            ),
            const Positioned(
              top: 128,
              right: -8,
              child: _FloatingChip(
                icon: Icons.add_circle_outline,
                label: 'Add\nRestaurants',
              ),
            ),
            const Positioned(
              bottom: 8,
              left: 22,
              child: _FloatingChip(
                icon: Icons.group_outlined,
                label: 'Share\nwith Friends',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: FoodColors.cream,
        borderRadius: BorderRadius.circular(16),
        boxShadow: FoodShadows.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: FoodColors.brown,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Hyderabad on a real Google Map, non-interactive,
/// used as the map illustration.
class _LiveMapPreview extends StatelessWidget {
  const _LiveMapPreview();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(17.3616, 78.4747),
          zoom: 12.5,
        ),
        zoomGesturesEnabled: false,
        scrollGesturesEnabled: false,
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        zoomControlsEnabled: false,
        myLocationButtonEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: false,
      ),
    );
  }
}
