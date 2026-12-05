import 'package:flutter/material.dart';

import '../screens/add/add_restaurant_screen.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/gate/auth_gate.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/my_submissions_screen.dart';
import '../screens/restaurant/restaurant_detail_screen.dart';
import '../screens/reviews/reviews_screen.dart';
import '../screens/saved/saved_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/shell/main_shell.dart';

/// Route names. Restaurant pages use the id in the path (/restaurant/<id>),
/// so refreshing the browser keeps the same restaurant open.
/// Explore and Map are tabs inside the shell, not separate routes.
class AppRoutes {
  static const gate = '/';
  static const onboarding = '/onboarding';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const home = '/home';
  static const collections = '/collections';
  static const addRestaurant = '/add-restaurant';
  static const editProfile = '/edit-profile';
  static const myContributions = '/my-contributions';
  static const settings = '/settings';
  static const _restaurantPrefix = '/restaurant/';
  static const _reviewsSuffix = '/reviews';

  static String restaurantPath(String id) => '$_restaurantPrefix$id';
  static String reviewsPath(String id) => '$_restaurantPrefix$id$_reviewsSuffix';

  static final Map<String, WidgetBuilder> _pages = {
    gate: (_) => const AuthGate(),
    onboarding: (_) => const OnboardingScreen(),
    signIn: (_) => const SignInScreen(),
    signUp: (_) => const SignUpScreen(),
    home: (_) => const MainShell(),
    collections: (_) => const SavedScreen(showBack: true),
    addRestaurant: (_) => const AddRestaurantScreen(),
    editProfile: (_) => const EditProfileScreen(),
    myContributions: (_) => const MySubmissionsScreen(),
    settings: (_) => const SettingsScreen(),
  };

  static Route<dynamic>? generate(RouteSettings settings) {
    final name = settings.name ?? gate;

    if (name.startsWith(_restaurantPrefix)) {
      var id = name.substring(_restaurantPrefix.length);
      final wantsReviews = id.endsWith(_reviewsSuffix);
      if (wantsReviews) {
        id = id.substring(0, id.length - _reviewsSuffix.length);
      }
      return MaterialPageRoute(
        builder: (_) =>
            wantsReviews ? ReviewsScreen(id: id) : RestaurantDetailScreen(id: id),
        settings: settings,
      );
    }

    final builder = _pages[name] ?? _pages[gate]!;
    return MaterialPageRoute(builder: builder, settings: settings);
  }
}
