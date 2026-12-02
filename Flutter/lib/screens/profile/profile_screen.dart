import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/submission.dart';
import '../../widgets/sign_in_required.dart';
import '../saved/saved_screen.dart';

/// Profile — matches the design: avatar, name, status pill, stats card, link list.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snapshot.data;
          if (user == null) {
            return const SignInRequired(
              icon: Icons.person_outline,
              title: 'Your profile',
              message: 'Sign in to see your saved places and contributions.',
            );
          }
          return _ProfileBody(key: ValueKey(user.uid), user: user);
        },
      ),
    );
  }
}

class _Stats {
  const _Stats(this.saved, this.added);

  final int saved;
  final int added;
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody({super.key, required this.user});

  final User user;

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  late Future<_Stats> _stats;

  @override
  void initState() {
    super.initState();
    _stats = _load();
  }

  Future<_Stats> _load() async {
    final saved = await restaurantRepository.savedPlaces();
    final added = await restaurantRepository.mySubmissions();
    return _Stats(saved.length, added.length);
  }

  String get _name {
    final name = widget.user.displayName;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    return (widget.user.email ?? 'Food explorer').split('@').first;
  }

  String get _initial => _name.isEmpty ? '?' : _name[0].toUpperCase();

  Future<void> _signOut() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await authService.signOut();
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not sign out. Try again.')));
    }
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final verified = widget.user.emailVerified;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined, color: FoodColors.espresso),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Settings are coming in the next update.')),
            ),
          ),
        ),
        Center(
          child: Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [FoodColors.caramel, FoodColors.brown],
              ),
            ),
            child: Text(
              _initial,
              style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(_name, style: displayFont(size: 24, weight: FontWeight.w700)),
        ),
        const SizedBox(height: 8),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: FoodColors.sand,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              verified ? 'Verified account' : 'Email not verified',
              style: const TextStyle(color: FoodColors.brown, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 22),
        FutureBuilder<_Stats>(
          future: _stats,
          builder: (context, snapshot) {
            final loaded = snapshot.hasData;
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: FoodColors.line),
              ),
              child: Row(
                children: [
                  _Stat(value: loaded ? '${snapshot.data!.saved}' : '–', label: 'Saved'),
                  const _StatDivider(),
                  const _Stat(value: '–', label: 'Reviews'),
                  const _StatDivider(),
                  _Stat(value: loaded ? '${snapshot.data!.added}' : '–', label: 'Added'),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FoodColors.line),
          ),
          child: Column(
            children: [
              _LinkRow(
                icon: Icons.bookmark_border,
                label: 'My Collections',
                onTap: () => _open(const _SavedPage()),
              ),
              const Divider(height: 1, indent: 52, color: FoodColors.line),
              _LinkRow(
                icon: Icons.storefront_outlined,
                label: 'My Contributions',
                onTap: () => _open(const MySubmissionsScreen()),
              ),
              const Divider(height: 1, indent: 52, color: FoodColors.line),
              _LinkRow(
                icon: Icons.emoji_events_outlined,
                label: 'Achievements',
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Achievements are coming in the next update.')),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        OutlinedButton.icon(
          onPressed: _signOut,
          icon: const Icon(Icons.logout, color: FoodColors.danger),
          label: const Text('Sign out', style: TextStyle(color: FoodColors.danger)),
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
          Text(value, style: displayFont(size: 22, weight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: FoodColors.mute, fontSize: 12)),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: FoodColors.line);
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: FoodColors.brown, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
            const Icon(Icons.chevron_right, color: FoodColors.mute),
          ],
        ),
      ),
    );
  }
}

/// Saved places as a pushed page, with a back arrow.
class _SavedPage extends StatelessWidget {
  const _SavedPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Collections')),
      body: const SavedScreen(),
    );
  }
}

/// Places the user suggested, with review status.
class MySubmissionsScreen extends StatefulWidget {
  const MySubmissionsScreen({super.key});

  @override
  State<MySubmissionsScreen> createState() => _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends State<MySubmissionsScreen> {
  late Future<List<Submission>> _future;

  @override
  void initState() {
    super.initState();
    _future = restaurantRepository.mySubmissions();
  }

  void _reload() {
    setState(() {
      _future = restaurantRepository.mySubmissions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Contributions')),
      body: FutureBuilder<List<Submission>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error is ApiException ? error.message : 'Could not load your contributions.'),
                  const SizedBox(height: 12),
                  TextButton(onPressed: _reload, child: const Text('Try again')),
                ],
              ),
            );
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'You have not suggested any restaurants yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: FoodColors.mute),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _SubmissionCard(submission: items[i]),
          );
        },
      ),
    );
  }
}

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({required this.submission});

  final Submission submission;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (submission.status) {
      'approved' => ('Approved', FoodColors.success),
      'rejected' => ('Not approved', FoodColors.danger),
      'withdrawn' => ('Withdrawn', FoodColors.mute),
      _ => ('Waiting for review', FoodColors.caramel),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: FoodColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(submission.name, style: displayFont(size: 18, weight: FontWeight.w700)),
                if (submission.address.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(submission.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: FoodColors.mute, fontSize: 13)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Text(label,
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
