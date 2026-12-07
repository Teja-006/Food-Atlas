import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/filter_pill.dart';
import '../../widgets/format.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/restaurant_image.dart';
import '../../widgets/restaurant_tile.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/state_views.dart';

/// "My Collections": the signed-in user's saved places, filterable by category.
/// Custom named collections need backend support that does not exist yet.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, this.showBack = false});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'My Collections',
              showBack: showBack,
              actions: [
                IconButton(
                  tooltip: 'New collection',
                  icon: const Icon(Icons.add),
                  onPressed: () => showFoodSnack(
                    context,
                    'Custom collections are coming soon. Saved places appear below.',
                  ),
                ),
              ],
            ),
            Expanded(
              child: StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (context, authSnapshot) {
                  if (authSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final user = authSnapshot.data;
                  if (user == null) return const _SignedOut();
                  return _SavedList(key: ValueKey(user.uid));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bookmark_border, size: 44, color: FoodColors.caramel),
            const SizedBox(height: 16),
            Text('Your saved places', style: displayFont(size: 22, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
              'Sign in to save restaurants and find them here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: FoodColors.mute, height: 1.5),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.signIn),
                child: const Text('Sign in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedList extends StatefulWidget {
  const _SavedList({super.key});

  @override
  State<_SavedList> createState() => _SavedListState();
}

class _SavedListState extends State<_SavedList> {
  String _category = '';

  @override
  void initState() {
    super.initState();
    savedPlacesStore.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: savedPlacesStore,
      builder: (context, _) {
        final store = savedPlacesStore;
        if (store.loading && store.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (store.error != null && store.items.isEmpty) {
          return ErrorState(message: store.error!, onRetry: () => store.refresh(force: true));
        }
        if (store.items.isEmpty) {
          return const EmptyState(
            icon: Icons.bookmark_border,
            title: 'Nothing saved yet',
            message: 'Tap the bookmark on any restaurant to save it here.',
          );
        }

        final categories = <String>[];
        for (final r in store.items) {
          if (r.category.isNotEmpty && !categories.contains(r.category)) {
            categories.add(r.category);
          }
        }
        final active = categories.contains(_category) ? _category : '';
        final items = active.isEmpty
            ? store.items
            : store.items.where((r) => r.category == active).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (categories.isNotEmpty)
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterPill(
                        label: 'All',
                        selected: active.isEmpty,
                        onTap: () => setState(() => _category = ''),
                      ),
                    ),
                    for (final c in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterPill(
                          label: c,
                          selected: active == c,
                          onTap: () => setState(() => _category = c),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                color: FoodColors.brown,
                onRefresh: () => store.refresh(force: true),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _CollectionRow(restaurant: items[i]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CollectionRow extends StatelessWidget {
  const _CollectionRow({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    return SoftCard(
      color: FoodColors.sand.o(0.6),
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.restaurantPath(r.id)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(width: 74, height: 62, child: RestaurantImage(url: r.heroImage)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                RatingLine(rating: r.rating, reviewCount: r.reviewCount),
                const SizedBox(height: 2),
                Text(
                  joinDistinct([r.cuisine, r.category]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: FoodColors.mute, fontSize: 12.5),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_horiz, color: FoodColors.espresso),
            onSelected: (value) async {
              if (value == 'open') {
                Navigator.of(context).pushNamed(AppRoutes.restaurantPath(r.id));
              } else {
                try {
                  await savedPlacesStore.toggle(r);
                } catch (_) {
                  if (context.mounted) showFoodSnack(context, 'Could not update saved places.');
                }
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'open', child: Text('View details')),
              PopupMenuItem(value: 'remove', child: Text('Remove from saved')),
            ],
          ),
        ],
      ),
    );
  }
}
