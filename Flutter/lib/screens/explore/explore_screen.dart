import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/filter_pill.dart';
import '../../widgets/restaurant_tile.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/state_views.dart';

/// Asks the Explore tab to show a search and/or category (sent from Home).
class ExploreRequest {
  const ExploreRequest({this.query = '', this.category = ''});

  final String query;
  final String category;
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.requests});

  /// The shell sets a new value here whenever Home wants Explore to filter.
  final ValueNotifier<ExploreRequest?>? requests;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _pageSize = 20;
  static const _sortOptions = {'rating': 'Top rated', 'name': 'Name A–Z'};

  final _searchController = TextEditingController();
  Timer? _debounce;

  String _query = '';
  String _category = '';
  String _sort = 'rating';
  bool _topRatedOnly = false; // client-side filter: rating >= 4.0
  List<CategoryCount> _categories = const [];

  final List<Restaurant> _items = [];
  int _total = 0;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    widget.requests?.addListener(_onRequest);
    _loadCategories();
    _load(reset: true);
  }

  void _onRequest() {
    final request = widget.requests?.value;
    if (request == null) return;
    _debounce?.cancel();
    _searchController.text = request.query;
    setState(() {
      _query = request.query;
      _category = request.category;
    });
    _load(reset: true);
  }

  @override
  void dispose() {
    widget.requests?.removeListener(_onRequest);
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await restaurantRepository.categories();
      if (mounted) setState(() => _categories = list);
    } catch (_) {
      // Category chips are optional; the list still works without them.
    }
  }

  Future<void> _load({required bool reset}) async {
    final requestId = ++_requestId;
    setState(() {
      if (reset) {
        _loading = true;
        _error = null;
      } else {
        _loadingMore = true;
      }
    });

    try {
      final page = await restaurantRepository.search(
        query: _query,
        category: _category,
        sort: _sort,
        skip: reset ? 0 : _items.length,
        limit: _pageSize,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(page.items);
        _total = page.total;
      });
    } on ApiException catch (e) {
      if (mounted && requestId == _requestId) setState(() => _error = e.message);
    } catch (_) {
      if (mounted && requestId == _requestId) {
        setState(() => _error = 'Could not load restaurants. Please try again.');
      }
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _onSearchChanged(String value) {
    setState(() {}); // refresh the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final query = value.trim();
      if (query == _query) return;
      _query = query;
      _load(reset: true);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  void _selectCategory(String name) {
    if (name == _category) return;
    setState(() => _category = name);
    _load(reset: true);
  }

  void _selectSort(String sort) {
    if (sort == _sort) return;
    setState(() => _sort = sort);
    _load(reset: true);
  }

  void _openRestaurant(Restaurant r) {
    Navigator.of(context).pushNamed(AppRoutes.restaurantPath(r.id));
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = _items.length < _total;
    final shown = _topRatedOnly
        ? _items.where((r) => r.rating >= 4.0).toList()
        : List<Restaurant>.of(_items);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ScreenHeader(title: 'Explore', showBack: false),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: 'Search restaurants, cuisines...',
                hintStyle: const TextStyle(color: FoodColors.mute, fontWeight: FontWeight.w500),
                prefixIcon: const Icon(Icons.search, color: FoodColors.espresso),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close, color: FoodColors.mute),
                        onPressed: _clearSearch,
                      ),
                filled: true,
                fillColor: FoodColors.cream,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: FoodColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: FoodColors.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: FoodColors.brown, width: 1.6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _gap(FilterPill(
                  label: 'All',
                  selected: _category.isEmpty,
                  onTap: () => _selectCategory(''),
                )),
                for (final c in _categories)
                  _gap(FilterPill(
                    label: c.name,
                    selected: _category == c.name,
                    onTap: () => _selectCategory(c.name),
                  )),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                PopupMenuButton<String>(
                  tooltip: 'Sort',
                  onSelected: _selectSort,
                  itemBuilder: (context) => [
                    for (final e in _sortOptions.entries)
                      PopupMenuItem<String>(
                        value: e.key,
                        child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                  ],
                  child: IgnorePointer(
                    child: FilterPill(
                      label: _sortOptions[_sort] ?? 'Sort',
                      icon: Icons.swap_vert,
                      trailingIcon: Icons.expand_more,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterPill(
                  label: 'Rating ≥ 4.0',
                  selected: _topRatedOnly,
                  onTap: () => setState(() => _topRatedOnly = !_topRatedOnly),
                ),
                const Spacer(),
                Text(
                  _loading && _items.isEmpty ? 'Loading…' : '$_total places',
                  style: const TextStyle(color: FoodColors.mute, fontSize: 12.5),
                ),
              ],
            ),
          ),
          Expanded(child: _body(shown, hasMore)),
        ],
      ),
    );
  }

  Widget _gap(Widget child) => Padding(padding: const EdgeInsets.only(right: 8), child: child);

  Widget _body(List<Restaurant> shown, bool hasMore) {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return ErrorState(message: _error!, onRetry: () => _load(reset: true));
    }
    if (shown.isEmpty && !hasMore) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'No restaurants match',
        message: _topRatedOnly
            ? 'No places rated 4.0 or higher here. Turn off the rating filter to see more.'
            : 'Try another search, or pick a different category.',
      );
    }

    return RefreshIndicator(
      color: FoodColors.brown,
      onRefresh: () => _load(reset: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: shown.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          if (i < shown.length) {
            final r = shown[i];
            return RestaurantTile(restaurant: r, onTap: () => _openRestaurant(r));
          }
          if (_error != null) {
            return Center(
              child: Text(_error!, style: const TextStyle(color: FoodColors.danger)),
            );
          }
          if (!hasMore) return const SizedBox(height: 4);
          return Center(
            child: SizedBox(
              width: 180,
              child: OutlinedButton(
                onPressed: _loadingMore ? null : () => _load(reset: false),
                child: _loadingMore
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Load more'),
              ),
            ),
          );
        },
      ),
    );
  }
}
