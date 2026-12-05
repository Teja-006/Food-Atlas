import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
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
import '../../widgets/screen_header.dart';
import '../../widgets/state_views.dart';

/// Map tab.
///
/// - On open: only the restaurants inside a 2 km circle around you are loaded
///   (central Hyderabad if location is unavailable).
/// - When you zoom or pan the map: the restaurants in the visible area are loaded,
///   so zooming out shows more places. The circle stays on your location.
class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  static const _radiusKm = 2.0;
  static const _circleLimit = 50;
  static const _viewLimit = 100;
  static const _circleZoom = 14.5;

  GoogleMapController? _controller;
  Timer? _debounce;

  LatLng _origin = hyderabad;
  bool _usingFallback = true;

  /// False while showing the circle, true after the user has moved the map.
  bool _viewMode = false;

  /// Set before the app moves the camera itself, so that move does not trigger a reload.
  bool _programmatic = false;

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
    _locate();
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

  /// Finds the user's position. Falls back to central Hyderabad if it can't.
  Future<void> _locate() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _useFallback();
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      setState(() {
        _origin = LatLng(position.latitude, position.longitude);
        _usingFallback = false;
      });
    } catch (_) {
      _useFallback();
      return;
    }
    await _showCircle();
  }

  void _useFallback() {
    if (!mounted) return;
    setState(() {
      _origin = hyderabad;
      _usingFallback = true;
    });
    _showCircle();
  }

  /// Moves the camera to the circle and loads the places inside it.
  Future<void> _showCircle() async {
    if (!mounted) return;
    setState(() => _viewMode = false);
    await _moveCamera(CameraUpdate.newLatLngZoom(_origin, _circleZoom));
    _fetchCircle();
  }

  /// Moves the camera and makes sure the next camera-idle event does not reload.
  Future<void> _moveCamera(CameraUpdate update) async {
    final c = _controller;
    if (c == null) return;
    _programmatic = true;
    await c.animateCamera(update);
  }

  void _onCameraIdle() {
    if (_programmatic) {
      _programmatic = false;
      return;
    }
    // The user moved or zoomed the map: load what is visible now.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _viewMode = true;
      _fetchView();
    });
  }

  Future<void> _fetchCircle() {
    return _run(() => restaurantRepository.search(
          category: _category,
          sort: 'rating',
          lat: _origin.latitude,
          lng: _origin.longitude,
          radiusKm: _radiusKm,
          limit: _circleLimit,
        ));
  }

  Future<void> _fetchView() async {
    final c = _controller;
    if (c == null) return;
    final region = await c.getVisibleRegion();
    final bbox = '${region.southwest.longitude},${region.southwest.latitude},'
        '${region.northeast.longitude},${region.northeast.latitude}';
    if (!mounted) return;
    await _run(() => restaurantRepository.search(
          category: _category,
          sort: 'rating',
          bbox: bbox,
          limit: _viewLimit,
        ));
  }

  /// Runs one load. Only the newest request updates the screen.
  Future<void> _run(Future<RestaurantPage> Function() load) async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await load();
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

  void _selectCategory(String name) {
    setState(() {
      _category = name;
      _selectedId = null;
    });
    _viewMode ? _fetchView() : _fetchCircle();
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
          center: _origin,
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
            _moveCamera(CameraUpdate.newLatLng(LatLng(r.lat, r.lng)));
          },
        ),
    };
  }

  String get _countText {
    if (_loading && _items.isEmpty) return 'Finding places…';
    final count = '$_total place${_total == 1 ? '' : 's'}';
    if (_viewMode) return '$count on this map';
    final where = _usingFallback ? 'central Hyderabad' : 'you';
    return '$count within 2 km of $where';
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
                _countText,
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
      return ErrorState(
        message: _error!,
        onRetry: () => _viewMode ? _fetchView() : _fetchCircle(),
      );
    }

    final selected = _selected;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(target: _origin, zoom: _circleZoom),
              style: foodMapStyle,
              markers: _markers(selected?.id),
              circles: _circles,
              onMapCreated: (c) {
                _controller = c;
                _showCircle();
              },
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
                  tooltip: _usingFallback ? 'Back to central Hyderabad' : 'Back to my location',
                  icon: const Icon(Icons.my_location, color: FoodColors.brown),
                  onPressed: _showCircle,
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
                    'No places here yet. Zoom out, or add one with the + button.',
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: FoodColors.caramel,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        r.rating > 0 ? r.rating.toStringAsFixed(1) : 'New',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (r.reviewCount > 0) ...[
                        const SizedBox(width: 5),
                        Text(
                          '(${r.reviewCount} reviews)',
                          style: const TextStyle(
                            color: FoodColors.mute,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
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
