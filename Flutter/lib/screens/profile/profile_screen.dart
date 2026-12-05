
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_services.dart';
import '../../core/profile_store.dart';
import '../../core/routes.dart';
import '../../core/services/upload_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_profile.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/user_avatar.dart';

/// Account tab.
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
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.settings),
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
        Icon(
          Icons.person_outline,
          size: 48,
          color: FoodColors.caramel,
        ),
        const SizedBox(height: 16),
        Text(
          'Your profile',
          style: displayFont(size: 24, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in to see your saved places and manage your account.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: FoodColors.mute,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: 200,
          child: FilledButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.signIn),
            child: const Text('Sign in'),
          ),
        ),
      ],
    );
  }
}

class _SignedIn extends StatefulWidget {
  const _SignedIn({required this.user});

  final User user;

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  final ImagePicker _picker = ImagePicker();
  final UploadService _uploadService = UploadService();

  bool _photoBusy = false;

  /// [reviews written, places added].
  late final Future<List<int?>> _stats = Future.wait<int?>([
    reviewRepository.countMine()
        .then<int?>((n) => n)
        .catchError((_) => null),
    submissionRepository.mine()
        .then<int?>((l) => l.length)
        .catchError((_) => null),
  ]);

  Future<void> _showPhotoOptions() async {
    if (_photoBusy) return;

    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: FoodColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: FoodColors.line,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Profile photo',
                  style: displayFont(
                    size: 21,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Update your Food Atlas profile picture',
                  style: TextStyle(color: FoodColors.mute),
                ),
                const SizedBox(height: 18),
                _PhotoOption(
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from gallery',
                  subtitle: 'Select an existing photo',
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),
                const Divider(),
                _PhotoOption(
                  icon: Icons.camera_alt_outlined,
                  title: 'Take a photo',
                  subtitle: 'Open your camera',
                  onTap: () => Navigator.pop(context, 'camera'),
                ),
                const Divider(),
                _PhotoOption(
                  icon: Icons.delete_outline,
                  title: 'Remove photo',
                  subtitle: 'Use your default avatar',
                  isDestructive: true,
                  onTap: () => Navigator.pop(context, 'remove'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || choice == null) return;

    if (choice == 'remove') {
      await _removePhoto();
    } else {
      await _pickAndUploadPhoto(
        choice == 'camera'
            ? ImageSource.camera
            : ImageSource.gallery,
      );
    }
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (file == null || !mounted) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      final confirmed = await _confirmPhoto(bytes);

      if (!confirmed || !mounted) return;

      await _saveNewPhoto(file);
    } catch (e) {
      if (mounted) {
        showFoodSnack(
          context,
          'Could not select the photo. Please try again.',
        );
      }
    }
  }

  Future<bool> _confirmPhoto(Uint8List bytes) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: FoodColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('Preview profile photo'),
          content: ClipOval(
            child: Image.memory(
              bytes,
              width: 180,
              height: 180,
              fit: BoxFit.cover,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: FoodColors.brown,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Use photo'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _saveNewPhoto(XFile file) async {
    setState(() => _photoBusy = true);

    try {
      // Upload to the dedicated profile-image endpoint.
      final uploaded = await _uploadService.uploadProfileImage(file);

      // Keep all other profile details unchanged.
      final next = profileStore.profile.copyWith(
        photoUrl: uploaded.url,
        photoPublicId: uploaded.publicId,
      );

      // The backend saves the new photo and then deletes the old one.
      final outcome = await profileStore.save(next);

      if (!mounted) return;

      showFoodSnack(
        context,
        outcome == SaveOutcome.synced
            ? 'Profile photo updated successfully.'
            : 'Photo saved on this device, but server sync failed.',
      );
    } catch (e) {
      if (mounted) {
        showFoodSnack(
          context,
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _photoBusy = false);
      }
    }
  }

  Future<void> _removePhoto() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: FoodColors.cream,
          title: const Text('Remove profile photo?'),
          content: const Text(
            'Your profile will use the default avatar instead.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: FoodColors.brown,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _photoBusy = true);

    try {
      final next = profileStore.profile.copyWith(
        photoUrl: '',
        photoPublicId: '',
      );

      final outcome = await profileStore.save(next);

      if (!mounted) return;

      showFoodSnack(
        context,
        outcome == SaveOutcome.synced
            ? 'Profile photo removed.'
            : 'Removed locally, but server sync failed.',
      );
    } catch (e) {
      if (mounted) {
        showFoodSnack(
          context,
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _photoBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return ListenableBuilder(
      listenable: profileStore,
      builder: (context, _) {
        final profile = profileStore.profile;

        final username = profile.username.isNotEmpty
            ? '@${profile.username}'
            : (user.email?.split('@').first ?? 'Food Explorer');

        final fullName = profile.fullName.isNotEmpty
            ? profile.fullName
            : displayNameOf(user);

        return Column(
          children: [
            // Profile picture with camera overlay.
            GestureDetector(
              onTap: _photoBusy ? null : _showPhotoOptions,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  UserAvatar(
                    user: user,
                    radius: 54,
                    photoUrl: profile.photoUrl,
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: FoodColors.brown,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: FoodColors.cream,
                        width: 3,
                      ),
                    ),
                    child: _photoBusy
                        ? const Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 17,
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Username instead of display name.
            Text(
              username,
              textAlign: TextAlign.center,
              style: displayFont(
                size: 25,
                weight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            // Food Explorer badge.
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: FoodColors.sand,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: FoodColors.line),
              ),
              child: Text(
                'Food Explorer',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: FoodColors.brown,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Personal details.
            SoftCard(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.person_outline,
                    label: 'Full name',
                    value: fullName,
                  ),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: profile.phone,
                  ),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.location_city_outlined,
                    label: 'City',
                    value: profile.city,
                  ),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Neighbourhood',
                    value: profile.neighbourhood,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Account statistics.
            SoftCard(
              color: FoodColors.sand.o(0.6),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ListenableBuilder(
                listenable: savedPlacesStore,
                builder: (context, _) => FutureBuilder<List<int?>>(
                  future: _stats,
                  builder: (context, snapshot) {
                    final data = snapshot.data;

                    String show(int? value) =>
                        value == null ? '–' : '$value';

                    return Row(
                      children: [
                        _Stat(
                          value: '${savedPlacesStore.count}',
                          label: 'Saved',
                        ),
                        const _StatDivider(),
                        _Stat(
                          value: show(data?[0]),
                          label: 'Reviews',
                        ),
                        const _StatDivider(),
                        _Stat(
                          value: show(data?[1]),
                          label: 'Added',
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Account menu.
            SoftCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuRow(
                    icon: Icons.bookmark_border,
                    label: 'My Collections',
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.collections),
                  ),
                  const Divider(),
                  _MenuRow(
                    icon: Icons.add_business_outlined,
                    label: 'My Contributions',
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.myContributions),
                  ),
                  const Divider(),
                  _MenuRow(
                    icon: Icons.emoji_events_outlined,
                    label: 'Achievements',
                    onTap: () => showFoodSnack(
                      context,
                      'Achievements are coming soon.',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PhotoOption extends StatelessWidget {
  const _PhotoOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red.shade700 : FoodColors.espresso;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color, size: 24),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: FoodColors.mute,
          fontSize: 12,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: FoodColors.espresso,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value.isEmpty ? 'Not added' : value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: value.isEmpty
                    ? FoodColors.mute
                    : FoodColors.espresso,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: FoodColors.mute,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: FoodColors.line,
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: FoodColors.espresso,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: FoodColors.espresso,
            ),
          ],
        ),
      ),
    );
  }
}
