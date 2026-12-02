import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/food_logo.dart';
import '../../widgets/page_dots.dart';
import '../../widgets/signature_food_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pageCount = 3;
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _finish() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pageCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: Skip appears after the first screen.
            SizedBox(
              height: 52,
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: _page > 0
                      ? TextButton(
                          onPressed: _finish,
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              color: FoodColors.brown,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _page = i),
                children: const [
                  _OnboardingPage(
                    illustration: _HyderabadIllustration(),
                    title: 'Explore Hyderabad\nThrough Food',
                    body:
                        'Find restaurants, hidden gems, and local favourites across the city.',
                  ),
                  _OnboardingPage(
                    illustration: _TopSpotsIllustration(),
                    title: 'Discover\nTop Food Spots',
                    body:
                        'From iconic restaurants to underrated local gems, find your next favourite meal.',
                  ),
                  _OnboardingPage(
                    illustration: _FoodMapIllustration(),
                    title: 'Make It\nYour Food Map',
                    body:
                        'Save places, add new spots, and share your food discoveries with your community.',
                  ),
                ],
              ),
            ),
            PageDots(count: _pageCount, index: _page),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: _page == 0
                  ? FilledButton(
                      onPressed: _finish,
                      child: const Text('Get Started  →'),
                    )
                  : Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Back',
                          onPressed: () => _goTo(_page - 1),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: isLast ? _finish : () => _goTo(_page + 1),
                            child: Text(isLast ? 'Get Started  →' : 'Next  →'),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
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
  });

  final Widget illustration;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: Center(child: illustration)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: displayFont(size: 30, weight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: FoodColors.mute,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

class _HyderabadIllustration extends StatelessWidget {
  const _HyderabadIllustration();

  @override
  Widget build(BuildContext context) {
    // Replace the placeholder arch with the Charminar photo when it is supplied.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FoodLogo(size: 48, showTagline: true),
        const SizedBox(height: 24),
        Container(
          width: 220,
          height: 220,
          decoration: const BoxDecoration(
            color: FoodColors.sand,
            borderRadius: BorderRadius.vertical(top: Radius.circular(110)),
          ),
          child: const Icon(
            Icons.account_balance_outlined,
            size: 110,
            color: FoodColors.caramel,
          ),
        ),
      ],
    );
  }
}

class _TopSpotsIllustration extends StatelessWidget {
  const _TopSpotsIllustration();

  @override
  Widget build(BuildContext context) {
    // Example card from the design. Replace with a real top-rated restaurant
    // from the API once it is connected.
    return const SignatureFoodCard(
      name: 'Paradise Biryani',
      location: 'Secunderabad  •  Biryani',
      rating: 4.8,
    );
  }
}

class _FoodMapIllustration extends StatelessWidget {
  const _FoodMapIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 230,
            height: 200,
            decoration: BoxDecoration(
              color: FoodColors.sand,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: FoodColors.line),
            ),
            child: const Icon(Icons.map_outlined, size: 80, color: FoodColors.beige),
          ),
          const Positioned(
            top: 10,
            child: Icon(Icons.location_on, size: 56, color: FoodColors.brown),
          ),
          const Positioned(top: 8, left: 0, child: _FloatingChip(icon: Icons.bookmark_border, label: 'Save\nPlaces')),
          const Positioned(bottom: 40, right: 0, child: _FloatingChip(icon: Icons.add_location_alt_outlined, label: 'Add\nRestaurants')),
          const Positioned(bottom: 0, left: 10, child: _FloatingChip(icon: Icons.group_outlined, label: 'Share\nwith Friends')),
        ],
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: FoodColors.espresso.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: FoodColors.brown),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.2),
          ),
        ],
      ),
    );
  }
}
