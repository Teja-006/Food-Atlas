import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/models/restaurant.dart';
import '../data/restaurant_repository.dart';
import 'api/api_client.dart';

/// App-wide cache of the signed-in user's saved places.
///
/// It only uses the existing [RestaurantRepository] (`savedPlaces` / `setSaved`)
/// so bookmarks on tiles, the detail page, the Saved tab and the Profile counts
/// always agree with each other.
class SavedPlacesStore extends ChangeNotifier {
  SavedPlacesStore(this._repo) {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _items = const [];
        _error = null;
        _loading = false;
        notifyListeners();
      } else {
        refresh();
      }
    });
  }

  final RestaurantRepository _repo;

  List<Restaurant> _items = const [];
  bool _loading = false;
  String? _error;

  List<Restaurant> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  int get count => _items.length;

  bool contains(String id) => _items.any((r) => r.id == id);

  Future<void> refresh() async {
    if (FirebaseAuth.instance.currentUser == null) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.savedPlaces();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Could not load saved places.';
    }
    _loading = false;
    notifyListeners();
  }

  /// Optimistically toggles a place; rolls back and rethrows on failure.
  Future<void> toggle(Restaurant restaurant) async {
    final wasSaved = contains(restaurant.id);
    final before = _items;
    _items = wasSaved
        ? _items.where((r) => r.id != restaurant.id).toList()
        : [restaurant, ..._items];
    notifyListeners();
    try {
      await _repo.setSaved(restaurant.id, saved: !wasSaved);
    } catch (_) {
      _items = before;
      notifyListeners();
      rethrow;
    }
  }
}
