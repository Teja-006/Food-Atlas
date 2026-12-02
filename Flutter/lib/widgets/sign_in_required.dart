import 'package:flutter/material.dart';

import '../core/routes.dart';
import '../core/theme/app_theme.dart';

/// Shown on tabs that need an account.
class SignInRequired extends StatelessWidget {
  const SignInRequired({super.key, required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: FoodColors.caramel),
            const SizedBox(height: 16),
            Text(title, style: displayFont(size: 22, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FoodColors.mute, height: 1.5),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.signIn),
                child: const Text('Sign in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
