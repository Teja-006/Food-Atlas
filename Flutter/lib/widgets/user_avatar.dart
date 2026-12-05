
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

String displayNameOf(User? user) {
  final name = user?.displayName?.trim() ?? '';
  if (name.isNotEmpty) return name;

  final email = user?.email ?? '';
  if (email.contains('@')) return email.split('@').first;

  return 'Food Explorer';
}

String initialOf(User? user) {
  final name = displayNameOf(user).trim();
  return name.isEmpty ? 'F' : name.substring(0, 1).toUpperCase();
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.user,
    this.radius = 18,
    this.onTap,
    this.photoUrl,
  });

  final User? user;
  final double radius;
  final VoidCallback? onTap;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final photo = (photoUrl?.trim().isNotEmpty ?? false)
        ? photoUrl!.trim()
        : user?.photoURL;

    final initial = _initialCircle();

    final avatar = (photo == null || photo.isEmpty)
        ? initial
        : ClipOval(
            child: SizedBox(
              width: radius * 2,
              height: radius * 2,
              child: Image.network(
                photo,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => initial,
              ),
            ),
          );

    if (onTap == null) return avatar;

    return GestureDetector(
      onTap: onTap,
      child: avatar,
    );
  }

  Widget _initialCircle() {
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FoodColors.brownLight, FoodColors.brown],
        ),
      ),
      child: Text(
        initialOf(user),
        style: displayFont(
          size: radius * 0.95,
          weight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
