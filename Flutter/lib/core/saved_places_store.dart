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
      final nextUid = user?.uid;
      if (_loadedUid == nextUid && _loadingUid == nextUid) return;
      if (user == null) {
        _items = const [];
        _error = null;
        _loading = false;
        _loadedUid = null;
        _loadingUid = null;
        _refreshFuture = null;
        notifyListeners();
      } else if (_loadedUid != nextUid) {
        _items = const [];
        _error = null;
        _loadedUid = null;
        refresh();
      }
    });
  }

  final RestaurantRepository _repo;

  List<Restaurant> _items = const [];
  bool _loading = false;
  String? _error;
  String? _loadedUid;
  String? _loadingUid;
  Future<void>? _refreshFuture;

  List<Restaurant> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  int get count => _items.length;

  bool contains(String id) => _items.any((r) => r.id == id);

  Future<void> refresh({bool force = false}) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Future<void>.value();

    if (_loadingUid == user.uid && _refreshFuture != null) {
      return _refreshFuture!;
    }
    if (!force && _loadedUid == user.uid) {
      return Future<void>.value();
    }

    _loadingUid = user.uid;
    _loading = true;
    _error = null;
    notifyListeners();

    final future = _performRefresh(user.uid);
    _refreshFuture = future;
    return future.whenComplete(() {
      if (_loadingUid == user.uid) {
        _loadingUid = null;
        _refreshFuture = null;
      }
    });
  }

  Future<void> _performRefresh(String uid) async {
    try {
      final items = await _repo.savedPlaces();
      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        _items = items;
        _loadedUid = uid;
      }
    } on ApiException catch (e) {
      if (FirebaseAuth.instance.currentUser?.uid == uid) _error = e.message;
    } catch (_) {
      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        _error = 'Could not load saved places.';
      }
    } finally {
      if (FirebaseAuth.instance.currentUser?.uid == uid) {
        _loading = false;
        notifyListeners();
      }
    }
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
