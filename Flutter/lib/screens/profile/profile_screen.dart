import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/user_avatar.dart';

/// Account tab. Name, email and the saved count come from Firebase and the
/// saved-places API. Review and contribution counts have no backend source yet,
/// so they show "–" instead of invented numbers.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              FirebaseAuth.instance.currentUser == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data ?? FirebaseAuth.instance.currentUser;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
                ),
              ),
              if (user == null)
                _GuestCard()
              else
                _SignedIn(user: user),
            ],
          );
        },
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        const Icon(Icons.person_outline, size: 48, color: FoodColors.caramel),
        const SizedBox(height: 16),
        Text('Your profile', style: displayFont(size: 24, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text(
          'Sign in to see your saved places and manage your account.',
          textAlign: TextAlign.center,
          style: TextStyle(color: FoodColors.mute, height: 1.5),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: 200,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.signIn),
            child: const Text('Sign in'),
          ),
        ),
      ],
    );
  }
}

class _SignedIn extends StatelessWidget {
  const _SignedIn({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        UserAvatar(user: user, radius: 44),
        const SizedBox(height: 14),
        Text(
          displayNameOf(user),
          textAlign: TextAlign.center,
          style: displayFont(size: 25, weight: FontWeight.w700),
        ),
        if ((user.email ?? '').isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(user.email!, style: const TextStyle(color: FoodColors.mute, fontSize: 13)),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          decoration: BoxDecoration(
            color: FoodColors.sand,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: FoodColors.line),
          ),
          child: const Text(
            'Food Explorer',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: FoodColors.brown),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.editProfile),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Edit profile'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
        ),
        const SizedBox(height: 22),
        SoftCard(
          color: FoodColors.sand.o(0.6),
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ListenableBuilder(
            listenable: savedPlacesStore,
            builder: (context, _) => Row(
              children: [
                _Stat(value: '${savedPlacesStore.count}', label: 'Saved'),
                const _StatDivider(),
                const _Stat(value: '–', label: 'Reviews'),
                const _StatDivider(),
                const _Stat(value: '–', label: 'Added'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _MenuRow(
                icon: Icons.bookmark_border,
                label: 'My Collections',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.collections),
              ),
              const Divider(),
              _MenuRow(
                icon: Icons.add_business_outlined,
                label: 'My Contributions',
                onTap: () => showFoodSnack(context, 'Contributions are coming soon.'),
              ),
              const Divider(),
              _MenuRow(
                icon: Icons.emoji_events_outlined,
                label: 'Achievements',
                onTap: () => showFoodSnack(context, 'Achievements are coming soon.'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: FoodColors.mute, fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 34, color: FoodColors.line);
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 22, color: FoodColors.espresso),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            ),
            const Icon(Icons.chevron_right, color: FoodColors.espresso),
          ],
        ),
      ),
    );
  }
}
