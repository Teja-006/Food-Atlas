import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/api/api_client.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/food_logo.dart';
import '../../widgets/restaurant_tile.dart';
import '../../widgets/signature_food_card.dart';
import '../../widgets/state_views.dart';
import '../explore/explore_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeData {
  const _HomeData(this.topRated, this.categories);

  final List<Restaurant> topRated;
  final List<CategoryCount> categories;
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final page = await restaurantRepository.search(sort: 'rating', limit: 6);
    final categories = await restaurantRepository
        .categories()
        .catchError((_) => <CategoryCount>[]);
    return _HomeData(page.items, categories);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future.catchError((_) => _HomeData(const [], const []));
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openRestaurant(Restaurant r) {
    Navigator.of(context).pushNamed(AppRoutes.restaurantPath(r.id));
  }

  void _openExplore() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(),
          body: const ExploreScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<_HomeData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _scroll(const [
                SizedBox(height: 120),
                Center(child: CircularProgressIndicator()),
              ]);
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              return _scroll([
                const SizedBox(height: 80),
                ErrorState(
                  message: error is ApiException
                      ? error.message
                      : 'Could not load Food Atlas.',
                  onRetry: () => setState(() => _future = _load()),
                ),
              ]);
            }
            final data = snapshot.data!;
            if (data.topRated.isEmpty) {
              return _scroll(const [
                SizedBox(height: 60),
                EmptyState(
                  icon: Icons.restaurant_menu,
                  title: 'No restaurants yet',
                  message: 'Approved restaurants will appear here.',
                ),
              ]);
            }
            return _scroll(_content(data));
          },
        ),
      ),
    );
  }

  Widget _scroll(List<Widget> children) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Row(
          children: [
            const FoodLogo(size: 26),
            const Spacer(),
            IconButton(
              tooltip: 'Notifications',
              onPressed: null,
              icon: const Icon(Icons.notifications_none, color: FoodColors.espresso),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(_greeting, style: displayFont(size: 26, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text(
          'Discover your next favourite meal in Hyderabad.',
          style: TextStyle(color: FoodColors.mute, fontSize: 15),
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: _openExplore,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: FoodColors.line),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, color: FoodColors.mute),
                SizedBox(width: 10),
                Text('Search restaurants, cuisines, areas',
                    style: TextStyle(color: FoodColors.mute, fontSize: 15)),
              ],
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  List<Widget> _content(_HomeData data) {
    final featured = data.topRated.first;
    return [
      const SizedBox(height: 22),
      Text('Top rated', style: displayFont(size: 22, weight: FontWeight.w700)),
      const SizedBox(height: 12),
      Center(
        child: SignatureFoodCard(
          name: featured.name,
          location: [featured.cuisine, featured.address]
              .where((s) => s.isNotEmpty)
              .join('  •  '),
          rating: featured.rating,
          imageUrl: featured.heroImage,
          onTap: () => _openRestaurant(featured),
        ),
      ),
      if (data.categories.isNotEmpty) ...[
        const SizedBox(height: 22),
        Text('Browse by cuisine', style: displayFont(size: 22, weight: FontWeight.w700)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in data.categories.take(8))
              ActionChip(
                label: Text(c.name),
                backgroundColor: Colors.white,
                side: const BorderSide(color: FoodColors.line),
                onPressed: _openExplore,
              ),
          ],
        ),
      ],
      const SizedBox(height: 26),
      Row(
        children: [
          Text('More to try', style: displayFont(size: 22, weight: FontWeight.w700)),
          const Spacer(),
          TextButton(onPressed: _openExplore, child: const Text('See all')),
        ],
      ),
      const SizedBox(height: 8),
      for (final r in data.topRated.skip(1).take(4)) ...[
        RestaurantTile(restaurant: r, onTap: () => _openRestaurant(r)),
        const SizedBox(height: 12),
      ],
    ];
  }
}
