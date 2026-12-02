import 'package:flutter/material.dart';

import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/restaurant/restaurant_detail_screen.dart';
import '../screens/shell/main_shell.dart';

/// Route names. Restaurant pages use the id in the path (/restaurant/<id>),
/// so refreshing the browser keeps the same restaurant open.
class AppRoutes {
  static const onboarding = '/';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const home = '/home';
  static const _restaurantPrefix = '/restaurant/';

  static String restaurantPath(String id) => '$_restaurantPrefix$id';

  static final Map<String, WidgetBuilder> _pages = {
    onboarding: (_) => const OnboardingScreen(),
    signIn: (_) => const SignInScreen(),
    signUp: (_) => const SignUpScreen(),
    home: (_) => const MainShell(),
  };

  static Route<dynamic>? generate(RouteSettings settings) {
    final name = settings.name ?? onboarding;

    if (name.startsWith(_restaurantPrefix)) {
      final id = name.substring(_restaurantPrefix.length);
      return MaterialPageRoute(
        builder: (_) => RestaurantDetailScreen(id: id),
        settings: settings,
      );
    }

    final builder = _pages[name] ?? _pages[onboarding]!;
    return MaterialPageRoute(builder: builder, settings: settings);
  }
}
