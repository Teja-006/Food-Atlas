import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/restaurant_tile.dart';
import '../../widgets/state_views.dart';

/// Saved places for the signed-in user. Requires login.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnapshot) {
          final user = authSnapshot.data;
          if (authSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (user == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bookmark_border, size: 44, color: FoodColors.caramel),
                    const SizedBox(height: 16),
                    Text('Your saved places',
                        style: displayFont(size: 22, weight: FontWeight.w700)),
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
          return _SavedList(key: ValueKey(user.uid));
        },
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
  late Future<List<Restaurant>> _future;

  @override
  void initState() {
    super.initState();
    _future = restaurantRepository.savedPlaces();
  }

  void _reload() => setState(() => _future = restaurantRepository.savedPlaces());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Restaurant>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return ErrorState(
            message: error is ApiException ? error.message : 'Could not load saved places.',
            onRetry: _reload,
          );
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.bookmark_border,
            title: 'Nothing saved yet',
            message: 'Tap the bookmark on any restaurant to save it here.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final r = items[i];
              return RestaurantTile(
                restaurant: r,
                onTap: () => Navigator.of(context)
                    .pushNamed(AppRoutes.restaurantPath(r.id))
                    .then((_) => _reload()),
              );
            },
          ),
        );
      },
    );
  }
}
