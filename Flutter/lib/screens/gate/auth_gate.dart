import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../widgets/food_logo.dart';
import '../auth/sign_in_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../shell/main_shell.dart';

/// First screen of the app. Waits for Firebase to restore the saved session:
/// - signed in            -> app (no login needed again)
/// - signed out, new user -> onboarding
/// - signed out, returning -> sign in
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: FoodLogo(size: 52)));
        }
        if (snapshot.data != null) return const MainShell();
        return appSettings.onboardingSeen ? const SignInScreen() : const OnboardingScreen();
      },
    );
  }
}
