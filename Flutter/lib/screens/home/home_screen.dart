
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/category_icons.dart';
import '../../widgets/food_logo.dart';
import '../../widgets/format.dart';
import '../../widgets/mood_ticker.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/restaurant_tile.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/signature_carousel.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/user_avatar.dart';

/// Switches the shell to the Explore tab, optionally pre-filling a search or category.
typedef ExploreOpener = void Function({
  String query,
  String category,
});

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onOpenExplore,
    this.onOpenMap,
    this.onOpenProfile,
  });

  final ExploreOpener? onOpenExplore;
  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenProfile;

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
    // Load both Home requirements together. Categories are shared/cached by
    // RestaurantRepository, so Explore and Map reuse the same request.
    final results = await Future.wait<dynamic>([
      restaurantRepository.search(sort: 'rating', limit: 12),
      restaurantRepository.categories().catchError((_) => <CategoryCount>[]),
    ]);
    final page = results[0] as RestaurantPage;
    final categories = results[1] as List<CategoryCount>;
    return _HomeData(page.items, categories);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());

    await _future.catchError(
      (_) => _HomeData(const [], const []),
    );
  }

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';

    return 'Good Evening';
  }

  void _openRestaurant(Restaurant restaurant) {
    Navigator.of(context).pushNamed(
      AppRoutes.restaurantPath(restaurant.id),
    );
  }

  void _openExploreTab() {
    widget.onOpenExplore?.call();
  }

  void _openExplore({
    String query = '',
    String category = '',
  }) {
    widget.onOpenExplore?.call(
      query: query,
      category: category,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: context.foodPrimary,
        onRefresh: _refresh,
        child: FutureBuilder<_HomeData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _scroll([
                SizedBox(height: 120),
                Center(
                  child: CircularProgressIndicator(),
                ),
              ]);
            }

            if (snapshot.hasError) {
              final error = snapshot.error;

              return _scroll([
                SizedBox(height: 60),
                ErrorState(
                  message: error is ApiException
                      ? error.message
                      : 'Could not load Food Atlas.',
                  onRetry: () {
                    setState(() => _future = _load());
                  },
                ),
              ]);
            }

            final data = snapshot.data!;

            if (data.topRated.isEmpty) {
              return _scroll(const [
                SizedBox(height: 40),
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

  /// Header, greeting and search stay on screen in every state.
  Widget _scroll(List<Widget> children) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        StreamBuilder<User?>(
          stream: FirebaseAuth.instance.userChanges(),
          builder: (context, snapshot) {
            final user =
                snapshot.data ?? FirebaseAuth.instance.currentUser;

            final signedIn = user != null;

            final first = signedIn
                ? displayNameOf(user).split(' ').first
                : '';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const FoodLogo(size: 40, showPin: false),
                    Spacer(),
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () {
                        showFoodSnack(
                          context,
                          'Notifications are coming soon.',
                        );
                      },
                      icon: Icon(
                        Icons.notifications_none,
                        color: context.foodText,
                      ),
                    ),
                    SizedBox(width: 4),
                    UserAvatar(
                      user: user,
                      radius: 17,
                      onTap: widget.onOpenProfile,
                    ),
                  ],
                ),

                SizedBox(height: 18),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        signedIn
                            ? '$_greeting, $first'
                            : _greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: displayFont(
                          size: 25,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.waving_hand_rounded,
                      color: context.foodAccent,
                      size: 22,
                    ),
                  ],
                ),

                SizedBox(height: 4),

                Text(
                  'Discover your next\nfavourite meal in Hyderabad.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            );
          },
        ),

        SizedBox(height: 16),

        _SearchBar(onTap: _openExploreTab),

        ...children,
      ],
    );
  }

  List<Widget> _content(_HomeData data) {
    // Prefer places that have a photo for the rotating signature card.
    final withPhoto = data.topRated
        .where((r) => r.heroImage != null)
        .toList();

    final pool = withPhoto.length >= 2
        ? withPhoto
        : data.topRated;

    final featured = pool.take(5).toList();

    final featuredIds = featured
        .map((r) => r.id)
        .toSet();

    var others = data.topRated
        .where((r) => !featuredIds.contains(r.id))
        .toList();

    if (others.isEmpty) {
      others = data.topRated;
    }

    final topCategories = data.categories.take(3).toList();

    return [
      SizedBox(height: 18),

      // Restaurant categories
      SizedBox(
        height: 84,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _CategoryTile(
              icon: Icons.grid_view_rounded,
              label: 'All',
              selected: true,
              onTap: _openExploreTab,
            ),

            for (final category in topCategories)
              _CategoryTile(
                icon: categoryIcon(category.name),
                label: category.name,
                onTap: () {
                  _openExplore(category: category.name);
                },
              ),

            _CategoryTile(
              icon: Icons.more_horiz,
              label: 'More',
              onTap: _openExploreTab,
            ),
          ],
        ),
      ),

      SizedBox(height: 8),

      // Existing featured restaurant carousel - unchanged.
      SignatureCarousel(
        items: featured,
        onOpen: _openRestaurant,
      ),

      SizedBox(height: 22),

      // Explore by Mood
      SectionHeader(
        title: 'Explore by Mood',
        actionLabel: 'See All',
        onAction: _openExploreTab,
      ),

      SizedBox(height: 10),

      // New continuously moving mood ticker.
      // Uses the existing Explore navigation and search.
      MoodTicker(
        onMoodSelected: (query) {
          _openExplore(query: query);
        },
      ),

      SizedBox(height: 24),

      // More restaurants
      SectionHeader(
        title: 'More to try',
        actionLabel: 'Map',
        onAction: widget.onOpenMap,
      ),

      SizedBox(height: 8),

      for (final restaurant in others.take(4)) ...[
        RestaurantTile(
          restaurant: restaurant,
          onTap: () => _openRestaurant(restaurant),
        ),
        SizedBox(height: 12),
      ],
    ];
  }
}

// --------------------------------------------------
// SEARCH BAR
// --------------------------------------------------

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      radius: 18,
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: context.foodText,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Search restaurants, cuisines...',
              style: TextStyle(
                color: context.foodMuted,
                fontSize: 14.5,
              ),
            ),
          ),
          Icon(
            Icons.tune,
            color: context.foodText,
            size: 21,
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// CATEGORY TILE
// --------------------------------------------------

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.only(right: 12),
        child: SizedBox(
          width: 62,
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: selected
                      ? context.foodPrimary
                      : context.foodCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected
                        ? context.foodPrimary
                        : context.foodBorder,
                  ),
                  boxShadow:
                      selected ? FoodShadows.soft : null,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: selected
                      ? Colors.white
                      : context.foodText,
                ),
              ),

              SizedBox(height: 6),

              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected
                      ? FontWeight.w800
                      : FontWeight.w600,
                  color: selected
                      ? context.foodPrimary
                      : context.foodText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
