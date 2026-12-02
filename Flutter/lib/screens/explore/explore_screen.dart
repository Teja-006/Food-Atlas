import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/restaurant_tile.dart';
import '../../widgets/state_views.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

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
    _loadCategories();
    _load(reset: true);
  }

  @override
  void dispose() {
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

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: FoodColors.brown,
        backgroundColor: Colors.white,
        side: const BorderSide(color: FoodColors.line),
        labelStyle: TextStyle(
          color: selected ? Colors.white : FoodColors.espresso,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = _items.length < _total;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Explore', style: displayFont(size: 30, weight: FontWeight.w700)),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search restaurants, cuisines, areas',
                    prefixIcon: const Icon(Icons.search, color: FoodColors.mute),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close, color: FoodColors.mute),
                            onPressed: _clearSearch,
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: FoodColors.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: FoodColors.line),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip('All', _category.isEmpty, () => _selectCategory('')),
                for (final c in _categories)
                  _chip(c.name, _category == c.name, () => _selectCategory(c.name)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _loading && _items.isEmpty ? 'Loading…' : '$_total restaurants',
                    style: const TextStyle(color: FoodColors.mute, fontSize: 13),
                  ),
                ),
                DropdownButton<String>(
                  value: _sort,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(14),
                  items: [
                    for (final e in _sortOptions.entries)
                      DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) _selectSort(v);
                  },
                ),
              ],
            ),
          ),
          Expanded(child: _body(hasMore)),
        ],
      ),
    );
  }

  Widget _body(bool hasMore) {
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _items.isEmpty) {
      return ErrorState(message: _error!, onRetry: () => _load(reset: true));
    }
    if (_items.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No restaurants match',
        message: 'Try another search, or pick a different category.',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: _items.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          if (i < _items.length) {
            final r = _items[i];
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
