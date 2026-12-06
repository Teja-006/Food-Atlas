
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/profile_store.dart';
import '../../core/routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_profile.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/user_avatar.dart';

const _textSizes = {
  'Small': 0.9,
  'Default': 1.0,
  'Large': 1.15,
};

String _textSizeLabel(double scale) {
  for (final e in _textSizes.entries) {
    if ((e.value - scale).abs() < 0.01) return e.key;
  }
  return 'Default';
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool get _signedIn => FirebaseAuth.instance.currentUser != null;

  Future<void> _sheet(Widget sheet) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          4,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(child: sheet),
      ),
    );
  }

  void _requireSignIn(VoidCallback action) {
    if (_signedIn) {
      action();
    } else {
      Navigator.of(context).pushNamed(AppRoutes.signIn);
    }
  }

  Future<void> _signOut() async {
    final navigator = Navigator.of(context);

    try {
      await authService.signOut();
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.signIn,
        (route) => false,
      );
    } catch (_) {
      if (mounted) {
        showFoodSnack(
          context,
          'Could not sign out. Please try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Settings'),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  profileStore,
                  appSettings,
                ]),
                builder: (context, _) {
                  final p = profileStore.profile;
                  final notifOn = p.notifyNearby || p.notifyWeekly;
                  final themeLabel =
                      appSettings.isDarkMode ? 'Dark' : 'Light';

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: [
                      SoftCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _Row(
                              icon: Icons.person_outline,
                              label: 'Account',
                              onTap: () => _requireSignIn(
                                () => Navigator.of(context).pushNamed(
                                  AppRoutes.editProfile,
                                ),
                              ),
                            ),
                            const Divider(),
                            _Row(
                              icon: Icons.notifications_none,
                              label: 'Notifications',
                              value: notifOn ? 'On' : 'Off',
                              onTap: () => _requireSignIn(
                                () => _sheet(
                                  const _NotificationsSheet(),
                                ),
                              ),
                            ),
                            const Divider(),
                            _Row(
                              icon: Icons.location_on_outlined,
                              label: 'Location',
                              value: p.city.isNotEmpty
                                  ? p.city
                                  : 'Hyderabad',
                              onTap: () => _requireSignIn(
                                () => _sheet(
                                  const _LocationSheet(),
                                ),
                              ),
                            ),
                            const Divider(),
                            _Row(
                              icon: Icons.text_fields,
                              label: 'Appearance',
                              value:
                                  '$themeLabel · ${_textSizeLabel(appSettings.textScale)}',
                              onTap: () => _sheet(
                                const _AppearanceSheet(),
                              ),
                            ),
                            const Divider(),
                            _Row(
                              icon: Icons.language,
                              label: 'Language',
                              value: 'English',
                              onTap: () => _sheet(
                                const _LanguageSheet(),
                              ),
                            ),
                            const Divider(),
                            _Row(
                              icon: Icons.lock_outline,
                              label: 'Privacy & Security',
                              onTap: () => _requireSignIn(
                                () => _sheet(
                                  const _PrivacySheet(),
                                ),
                              ),
                            ),
                            const Divider(),
                            _Row(
                              icon: Icons.help_outline,
                              label: 'Help & Support',
                              onTap: () => _sheet(
                                const _HelpSheet(),
                              ),
                            ),
                            const Divider(),
                            _Row(
                              icon: Icons.info_outline,
                              label: 'About Food Atlas',
                              onTap: () => showAboutDialog(
                                context: context,
                                applicationName: 'Food Atlas',
                                applicationVersion: '0.1.0',
                                children: const [
                                  Text(
                                    'Discover, save and share the best food in Hyderabad.',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_signedIn) ...[
                        const SizedBox(height: 20),
                        OutlinedButton.icon(
                          onPressed: _signOut,
                          icon: const Icon(
                            Icons.logout,
                            size: 19,
                            color: FoodColors.danger,
                          ),
                          label: const Text(
                            'Sign out',
                            style: TextStyle(
                              color: FoodColors.danger,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
              color: colors.onSurface,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: colors.onSurface,
                ),
              ),
            ),
            if (value != null) ...[
              Text(
                value!,
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              Icons.chevron_right,
              color: colors.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.text, {this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: displayFont(
              size: 22,
              weight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> _saveProfile(
  BuildContext context,
  UserProfile profile,
) async {
  final messenger = ScaffoldMessenger.of(context);

  try {
    final outcome = await profileStore.save(profile);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            outcome == SaveOutcome.synced
                ? 'Saved'
                : 'Saved on this device. Server sync is not available yet.',
          ),
        ),
      );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Could not save. Please try again.'),
      ),
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: profileStore,
      builder: (context, _) {
        final p = profileStore.profile;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetTitle('Notifications'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'New restaurants near me',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              value: p.notifyNearby,
              trackColor: _track,
              onChanged: (v) => _saveProfile(
                context,
                p.copyWith(notifyNearby: v),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Weekly picks by email',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              value: p.notifyWeekly,
              trackColor: _track,
              onChanged: (v) => _saveProfile(
                context,
                p.copyWith(notifyWeekly: v),
              ),
            ),
          ],
        );
      },
    );
  }
}

final WidgetStateProperty<Color?> _track =
    WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.selected)
      ? FoodColors.brown
      : null,
);

class _LocationSheet extends StatefulWidget {
  const _LocationSheet();

  @override
  State<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends State<_LocationSheet> {
  late final _city = TextEditingController(
    text: profileStore.profile.city,
  );

  late final _area = TextEditingController(
    text: profileStore.profile.neighbourhood,
  );

  bool _busy = false;

  @override
  void dispose() {
    _city.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);

    final navigator = Navigator.of(context);

    await _saveProfile(
      context,
      profileStore.profile.copyWith(
        city: _city.text.trim(),
        neighbourhood: _area.text.trim(),
      ),
    );

    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetTitle(
          'Location',
          subtitle: 'Used to tailor recommendations to your area.',
        ),
        AppTextField(
          label: 'City',
          icon: Icons.location_city_outlined,
          controller: _city,
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Neighbourhood',
          icon: Icons.place_outlined,
          controller: _area,
        ),
        const SizedBox(height: 18),
        FoodButton(
          label: 'Save',
          busy: _busy,
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}

class _AppearanceSheet extends StatelessWidget {
  const _AppearanceSheet();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        final scale = appSettings.textScale;
        final isDark = appSettings.isDarkMode;
        final colors = Theme.of(context).colorScheme;

        Widget themeOption({
          required String label,
          required IconData icon,
          required bool selected,
          required VoidCallback onTap,
        }) {
          return Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primary
                      : colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected
                        ? colors.primary
                        : colors.outlineVariant,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: 25,
                      color: selected
                          ? colors.onPrimary
                          : colors.onSurface,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? colors.onPrimary
                            : colors.onSurface,
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(height: 6),
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: colors.onPrimary,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetTitle(
              'Appearance',
              subtitle: 'Choose your preferred theme and text size.',
            ),
            Text(
              'Theme',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                themeOption(
                  label: 'Light',
                  icon: Icons.light_mode_outlined,
                  selected: !isDark,
                  onTap: () => appSettings.setThemeMode('light'),
                ),
                const SizedBox(width: 12),
                themeOption(
                  label: 'Dark',
                  icon: Icons.dark_mode_outlined,
                  selected: isDark,
                  onTap: () => appSettings.setThemeMode('dark'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Text size',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final e in _textSizes.entries) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: () => appSettings.setTextScale(e.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: (e.value - scale).abs() < 0.01
                              ? colors.primary
                              : colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: (e.value - scale).abs() < 0.01
                                ? colors.primary
                                : colors.outlineVariant,
                          ),
                        ),
                        child: Text(
                          e.key,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: (e.value - scale).abs() < 0.01
                                ? colors.onPrimary
                                : colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (e.key != _textSizes.keys.last)
                    const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Theme: ${isDark ? 'Dark' : 'Light'}',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetTitle('Language'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'English',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          trailing: Icon(
            Icons.check_circle,
            color: colors.primary,
          ),
        ),
        const ListTile(
          enabled: false,
          contentPadding: EdgeInsets.zero,
          title: Text('తెలుగు (Telugu)'),
          subtitle: Text('Coming soon'),
        ),
        const ListTile(
          enabled: false,
          contentPadding: EdgeInsets.zero,
          title: Text('हिन्दी (Hindi)'),
          subtitle: Text('Coming soon'),
        ),
      ],
    );
  }
}

class _PrivacySheet extends StatefulWidget {
  const _PrivacySheet();

  @override
  State<_PrivacySheet> createState() => _PrivacySheetState();
}

class _PrivacySheetState extends State<_PrivacySheet> {
  bool _busy = false;

  Future<void> _run(
    Future<void> Function() action,
    String success,
  ) async {
    setState(() => _busy = true);

    final messenger = ScaffoldMessenger.of(context);

    try {
      await action();
      messenger.showSnackBar(
        SnackBar(content: Text(success)),
      );
    } on AuthException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on FirebaseAuthException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Something went wrong.'),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Something went wrong.'),
        ),
      );
    }

    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return const SizedBox.shrink();

    final email = user.email ?? '';
    final usesPassword =
        user.providerData.any((p) => p.providerId == 'password');
    final provider = usesPassword ? 'Email and password' : 'Google';
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetTitle('Privacy & Security'),
        Row(
          children: [
            UserAvatar(user: user, radius: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    email,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Signed in with $provider',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Icon(
              user.emailVerified
                  ? Icons.verified_outlined
                  : Icons.mark_email_unread_outlined,
              size: 20,
              color: user.emailVerified
                  ? FoodColors.success
                  : FoodColors.caramel,
            ),
            const SizedBox(width: 10),
            Text(
              user.emailVerified
                  ? 'Email verified'
                  : 'Email not verified',
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!user.emailVerified && email.isNotEmpty)
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => _run(
                      () => user.sendEmailVerification(),
                      'Verification email sent.',
                    ),
            child: const Text('Send verification email'),
          ),
        if (usesPassword && email.isNotEmpty) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => _run(
                      () => authService.sendPasswordReset(email),
                      'Password reset email sent.',
                    ),
            child: const Text('Change password'),
          ),
        ],
      ],
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  static const _faqs = [
    (
      'How do I save a place?',
      'Tap the bookmark on any restaurant. Saved places appear under Account › My Collections.',
    ),
    (
      'How do I find food on the map?',
      'Open the Map tab to see restaurants as pins. Tap a pin to preview it, or a category to filter.',
    ),
    (
      'How do I leave a review?',
      'Open a restaurant, go to Reviews, and tap Write a Review. You need to be signed in.',
    ),
    (
      'How do I change my details?',
      'Go to Account › Edit profile to update your name, photo, location and notifications.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SheetTitle('Help & Support'),
        for (final (q, a) in _faqs)
          Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent,
            ),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              expandedCrossAxisAlignment:
                  CrossAxisAlignment.start,
              title: Text(
                q,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
              children: [
                Text(
                  a,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
