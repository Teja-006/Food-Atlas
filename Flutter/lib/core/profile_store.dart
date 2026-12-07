import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/models/user_profile.dart';
import '../data/profile_repository.dart';
import 'api/api_client.dart';
import 'app_settings.dart';

enum SaveOutcome {
  /// Saved to Firebase, this device and the Food Atlas server.
  synced,

  /// Saved to Firebase and this device; the server did not accept the profile.
  deviceOnly,
}

/// The signed-in user's profile.
///
/// Name and photo are stored in Firebase Auth. All fields are cached on this
/// device, and sent to the backend through [ProfileRepository] when it accepts them.
class ProfileStore extends ChangeNotifier {
  ProfileStore(this._repo) {
    FirebaseAuth.instance.authStateChanges().listen(_onUser);
  }

  final ProfileRepository _repo;

  UserProfile _profile = const UserProfile();
  String? _uid;
  bool _loading = false;
  String? _loadedUid;
  String? _loadingUid;
  Future<void>? _loadFuture;

  UserProfile get profile => _profile;
  bool get loading => _loading;

  String get _cacheKey => 'profile_$_uid';

  UserProfile _fromFirebase(User user) => UserProfile(
        fullName: user.displayName ?? '',
        photoUrl: user.photoURL ?? '',
      );

  void _onUser(User? user) {
    final nextUid = user?.uid;
    if (_uid == nextUid) return;

    _uid = nextUid;
    _loadedUid = null;
    _loadingUid = null;
    _loadFuture = null;

    if (user == null) {
      _profile = const UserProfile();
      _loading = false;
      notifyListeners();
    } else {
      _profile = _fromFirebase(user);
      notifyListeners();
      _load(user);
    }
  }

  Future<void> _load(User user, {bool force = false}) {
    if (_uid != user.uid) _uid = user.uid;

    if (_loadingUid == user.uid && _loadFuture != null) {
      return _loadFuture!;
    }
    if (!force && _loadedUid == user.uid) {
      return Future<void>.value();
    }

    _loadingUid = user.uid;
    final future = _performLoad(user);
    _loadFuture = future;
    return future.whenComplete(() {
      if (_loadingUid == user.uid) {
        _loadingUid = null;
        _loadFuture = null;
      }
    });
  }

  Future<void> _performLoad(User user) async {
    var next = _fromFirebase(user);
    final cached = AppSettings.instance.getString(_cacheKey);
    if (cached != null) {
      try {
        next = next.overlay(UserProfile.fromJson(jsonDecode(cached) as Map<String, dynamic>));
      } catch (_) {}
    }
    _profile = next;
    _loading = true;
    notifyListeners();

    try {
      final remote = await _repo.fetch();
      if (_uid == user.uid) {
        _profile = _profile.overlay(remote);
        await _cache();
      }
    } catch (_) {
      // Keep Firebase + local values. A manual reload can retry later.
    } finally {
      if (_uid == user.uid) {
        _loadedUid = user.uid;
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// Force a profile refresh when the user explicitly requests one.
  Future<void> reload() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) await _load(user, force: true);
  }

  Future<void> _cache() async {
    if (_uid == null) return;
    await AppSettings.instance.setString(_cacheKey, jsonEncode(_profile.toJson()));
  }

  /// Saves [next]. Throws only if Firebase itself rejects the change.
  Future<SaveOutcome> save(UserProfile next) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (next.fullName.isNotEmpty && next.fullName != user.displayName) {
        await user.updateDisplayName(next.fullName);
      }
      final photo = next.photoUrl.isEmpty ? null : next.photoUrl;
      if (photo != user.photoURL) {
        await user.updatePhotoURL(photo);
      }
    }
    _profile = next;
    _loadedUid = user?.uid ?? _uid;
    await _cache();
    notifyListeners();

    try {
      await _repo.update(next);
      return SaveOutcome.synced;
    } on ApiException {
      return SaveOutcome.deviceOnly;
    }
  }
}
