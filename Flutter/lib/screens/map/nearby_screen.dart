import 'dart:async';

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

/// Map tab. Shows only the restaurants inside a 2 km circle around the middle of the map.
/// Moving or zooming the map loads the places in the new circle, so the app never downloads
/// the whole city at once.
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  static const _radiusKm = 2.0;
  static const _limit = 50;

  GoogleMapController? _controller;
  Timer? _debounce;
  LatLng _center = hyderabad;

  String _category = '';
  List<CategoryCount> _categories = const [];
  List<Restaurant> _items = const [];
  int _total = 0;
  String? _selectedId;
  bool _loading = true;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _fetch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await restaurantRepository.categories();
      if (mounted) setState(() => _categories = list);
    } catch (_) {
      // The filter row still offers "All".
    }
  }

  Future<void> _fetch() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await restaurantRepository.search(
        category: _category,
        sort: 'rating',
        lat: _center.latitude,
        lng: _center.longitude,
        radiusKm: _radiusKm,
        limit: _limit,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _items = page.items.where((r) => r.lat != 0 || r.lng != 0).toList();
        _total = page.total;
        _loading = false;
        if (_items.every((r) => r.id != _selectedId)) _selectedId = null;
      });
    } on ApiException catch (e) {
      if (mounted && requestId == _requestId) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted && requestId == _requestId) {
        setState(() {
          _error = 'Could not load the map. Please try again.';
          _loading = false;
        });
      }
    }
  }

  /// Runs after the user stops moving or zooming the map.
  void _onCameraIdle() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) _fetch();
    });
  }

  void _selectCategory(String name) {
    setState(() {
      _category = name;
      _selectedId = null;
    });
    _fetch();
  }

  Future<void> _recenter() async {
    await _controller?.animateCamera(CameraUpdate.newLatLngZoom(hyderabad, 14));
  }

  Restaurant? get _selected {
    if (_items.isEmpty) return null;
    for (final r in _items) {
      if (r.id == _selectedId) return r;
    }
    return _items.first;
  }

  Set<Circle> get _circles => {
        Circle(
          circleId: const CircleId('two-km'),
          center: _center,
          radius: _radiusKm * 1000,
          fillColor: FoodColors.brown.o(0.08),
          strokeColor: FoodColors.brown.o(0.55),
          strokeWidth: 2,
        ),
      };

  Set<Marker> _markers(String? selectedId) {
    return {
      for (final r in _items)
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
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _loading && _items.isEmpty
                    ? 'Finding places…'
                    : '$_total place${_total == 1 ? '' : 's'} within 2 km of the map centre',
                style: const TextStyle(color: FoodColors.mute, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_error != null && _items.isEmpty) {
      return ErrorState(message: _error!, onRetry: _fetch);
    }

    final selected = _selected;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: const CameraPosition(target: hyderabad, zoom: 14),
              style: foodMapStyle,
              markers: _markers(selected?.id),
              circles: _circles,
              onMapCreated: (c) => _controller = c,
              onCameraMove: (position) => _center = position.target,
              onCameraIdle: _onCameraIdle,
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              minMaxZoomPreference: const MinMaxZoomPreference(11, 18),
            ),
            Positioned(
              right: 14,
              bottom: selected == null ? 14 : 112,
              child: Material(
                color: FoodColors.cream,
                shape: const CircleBorder(),
                elevation: 3,
                child: IconButton(
                  tooltip: 'Back to Charminar',
                  icon: const Icon(Icons.my_location, color: FoodColors.brown),
                  onPressed: _recenter,
                ),
              ),
            ),
            if (_loading && _items.isNotEmpty)
              const Positioned(
                top: 12,
                right: 12,
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            if (!_loading && _items.isEmpty)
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
                    'No places within 2 km of this spot. Move the map to explore.',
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
