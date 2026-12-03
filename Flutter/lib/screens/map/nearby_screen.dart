import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/filter_pill.dart';
import '../../widgets/format.dart';
import '../../widgets/map_pin.dart';
import '../../widgets/restaurant_image.dart';
import '../../widgets/restaurant_tile.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/state_views.dart';

/// Map tab: restaurants on a Google Map using their coordinates from the API.
/// Requires the Google Maps JavaScript API key in `web/index.html`.
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  static const _pageSize = 20;
  static const _maxPages = 3;

  GoogleMapController? _controller;

  List<Restaurant> _all = const [];
  List<CategoryCount> _categories = const [];
  String _category = '';
  String? _selectedId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = <Restaurant>[];
      var total = 0;
      for (var page = 0; page < _maxPages; page++) {
        final result = await restaurantRepository.search(
          sort: 'rating',
          skip: items.length,
          limit: _pageSize,
        );
        items.addAll(result.items);
        total = result.total;
        if (result.items.isEmpty || items.length >= total) break;
      }
      List<CategoryCount> categories = const [];
      try {
        categories = await restaurantRepository.categories();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _all = items.where((r) => r.lat != 0 || r.lng != 0).toList();
        _categories = categories;
        _selectedId = _all.isEmpty ? null : _all.first.id;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load the map. Please try again.';
        _loading = false;
      });
    }
  }

  List<Restaurant> get _visible =>
      _category.isEmpty ? _all : _all.where((r) => r.category == _category).toList();

  Restaurant? get _selected {
    for (final r in _visible) {
      if (r.id == _selectedId) return r;
    }
    return _visible.isEmpty ? null : _visible.first;
  }

  Future<void> _recenter() async {
    final c = _controller;
    if (c == null) return;
    final items = _visible;
    try {
      if (items.isEmpty) {
        await c.animateCamera(CameraUpdate.newLatLngZoom(hyderabad, 11.5));
        return;
      }
      var minLat = items.first.lat, maxLat = items.first.lat;
      var minLng = items.first.lng, maxLng = items.first.lng;
      for (final r in items) {
        if (r.lat < minLat) minLat = r.lat;
        if (r.lat > maxLat) maxLat = r.lat;
        if (r.lng < minLng) minLng = r.lng;
        if (r.lng > maxLng) maxLng = r.lng;
      }
      if ((maxLat - minLat).abs() < 1e-5 && (maxLng - minLng).abs() < 1e-5) {
        await c.animateCamera(CameraUpdate.newLatLngZoom(LatLng(minLat, minLng), 15));
        return;
      }
      await c.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          60,
        ),
      );
    } catch (_) {
      // The map may not be laid out yet; the user can tap the recenter button.
    }
  }

  void _selectCategory(String name) {
    setState(() {
      _category = name;
      _selectedId = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _recenter());
  }

  Set<Marker> _markers(List<Restaurant> items, String? selectedId) {
    return {
      for (final r in items)
        Marker(
          markerId: MarkerId(r.id),
          position: LatLng(r.lat, r.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            r.id == selectedId ? BitmapDescriptor.hueRed : BitmapDescriptor.hueOrange,
          ),
          onTap: () {
            setState(() => _selectedId = r.id);
            _controller?.animateCamera(CameraUpdate.newLatLng(LatLng(r.lat, r.lng)));
          },
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(title: 'Nearby', showBack: false),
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
                    selected: _category.isEmpty,
                    onTap: () => _selectCategory(''),
                  ),
                ),
                for (final c in _categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterPill(
                      label: c.name,
                      selected: _category == c.name,
                      onTap: () => _selectCategory(c.name),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorState(message: _error!, onRetry: _load);

    final items = _visible;
    final selected = _selected;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: const CameraPosition(target: hyderabad, zoom: 11.5),
              style: foodMapStyle,
              markers: _markers(items, selected?.id),
              onMapCreated: (c) {
                _controller = c;
                WidgetsBinding.instance.addPostFrameCallback((_) => _recenter());
              },
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              minMaxZoomPreference: const MinMaxZoomPreference(3, 19),
            ),
            Positioned(
              right: 14,
              bottom: selected == null ? 14 : 112,
              child: Material(
                color: FoodColors.cream,
                shape: const CircleBorder(),
                elevation: 3,
                child: IconButton(
                  tooltip: 'Show all places',
                  icon: const Icon(Icons.my_location, color: FoodColors.brown),
                  onPressed: _recenter,
                ),
              ),
            ),
            if (items.isEmpty)
              Positioned(
                left: 24,
                right: 24,
                top: 40,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: FoodColors.cream,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: FoodShadows.soft,
                  ),
                  child: const Text(
                    'No places with a map location here yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            if (selected != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: _SelectedCard(restaurant: selected),
              ),
          ],
        ),
      ),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.restaurant});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.restaurantPath(r.id)),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: FoodColors.cream,
          borderRadius: BorderRadius.circular(22),
          boxShadow: FoodShadows.lifted,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(width: 64, height: 64, child: RestaurantImage(url: r.heroImage)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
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
            const Icon(Icons.arrow_forward, size: 20, color: FoodColors.espresso),
          ],
        ),
      ),
    );
  }
}
