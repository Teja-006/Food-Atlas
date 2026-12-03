import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../widgets/bottom_nav.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../map/nearby_screen.dart';
import '../profile/profile_screen.dart';

/// Signed-in app shell with the persistent bottom navigation.
/// Tabs: Home, Explore, Map, Account. The centre "+" opens Add a Restaurant.
/// Everything that filters Explore (categories, moods, search) switches to the
/// Explore tab so the bottom bar never disappears.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _exploreRequest = ValueNotifier<ExploreRequest?>(null);
  int _index = 0;
  bool _mapVisited = false;

  @override
  void initState() {
    super.initState();
    // Start loading saved places and the profile as soon as the app opens.
    savedPlacesStore.refresh();
    profileStore.reload();
  }

  @override
  void dispose() {
    _exploreRequest.dispose();
    super.dispose();
  }

  void _select(int i) => setState(() {
        _index = i;
        if (i == 2) _mapVisited = true; // build the map only once it is shown
      });

  void _openExplore({String query = '', String category = ''}) {
    _exploreRequest.value = ExploreRequest(query: query, category: category);
    _select(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(
            onOpenExplore: _openExplore,
            onOpenMap: () => _select(2),
            onOpenProfile: () => _select(3),
          ),
          ExploreScreen(requests: _exploreRequest),
          _mapVisited ? const NearbyScreen() : const SizedBox.shrink(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: FoodBottomBar(
        index: _index,
        onSelect: _select,
        onAdd: () => Navigator.of(context).pushNamed(AppRoutes.addRestaurant),
      ),
    );
  }
}
