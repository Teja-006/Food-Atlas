import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/profile_store.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_profile.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/user_avatar.dart';

/// Edit profile: personal details, location, photo link and notifications.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _phone;
  late final TextEditingController _city;
  late final TextEditingController _area;
  late final TextEditingController _photo;
  String _dob = '';
  String _gender = '';
  bool _notifyNearby = true;
  bool _notifyWeekly = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = profileStore.profile;
    final user = FirebaseAuth.instance.currentUser;
    _name = TextEditingController(text: p.fullName.isNotEmpty ? p.fullName : (user?.displayName ?? ''));
    _username = TextEditingController(text: p.username);
    _phone = TextEditingController(text: p.phone);
    _city = TextEditingController(text: p.city);
    _area = TextEditingController(text: p.neighbourhood);
    _photo = TextEditingController(text: p.photoUrl);
    _dob = p.dateOfBirth;
    _gender = _genders.contains(p.gender) ? p.gender : '';
    _notifyNearby = p.notifyNearby;
    _notifyWeekly = p.notifyWeekly;
  }

  @override
  void dispose() {
    for (final c in [_name, _username, _phone, _city, _area, _photo]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _dobLabel {
    final d = DateTime.tryParse(_dob);
    if (d == null) return 'Select date';
    return '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_dob) ?? DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _dob = '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  String? _validatePhone(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final digits = t.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length < 7 || digits.length > 15 ? 'Enter a valid phone number' : null;
  }

  String? _validatePhoto(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final uri = Uri.tryParse(t);
    final ok = uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
    return ok ? null : 'Enter a link starting with https://';
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final next = UserProfile(
      fullName: _name.text.trim(),
      username: _username.text.trim(),
      phone: _phone.text.trim(),
      dateOfBirth: _dob,
      gender: _gender,
      city: _city.text.trim(),
      neighbourhood: _area.text.trim(),
      photoUrl: _photo.text.trim(),
      notifyNearby: _notifyNearby,
      notifyWeekly: _notifyWeekly,
    );
    try {
      final outcome = await profileStore.save(next);
      if (!mounted) return;
      Navigator.of(context).pop();
      showFoodSnack(
        context,
        outcome == SaveOutcome.synced
            ? 'Profile saved'
            : 'Profile saved on this device. Server sync is not available yet.',
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = e.message ?? 'Could not save your profile.');
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not save your profile.');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Edit profile'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(child: UserAvatar(user: user, radius: 40)),
                          const SizedBox(height: 20),
                          _Section(
                            title: 'Personal details',
                            children: [
                              _Labeled(
                                'Full name',
                                AppTextField(
                                  label: 'Your name',
                                  controller: _name,
                                  validator: (v) =>
                                      (v ?? '').trim().length < 2 ? 'Enter your name' : null,
                                ),
                              ),
                              _Labeled(
                                'Username',
                                AppTextField(label: 'Choose a username', controller: _username),
                              ),
                              _Labeled(
                                'Phone number',
                                AppTextField(
                                  label: 'Phone number',
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                  validator: _validatePhone,
                                ),
                              ),
                              _Labeled('Date of birth', _DobField(label: _dobLabel, onTap: _pickDob)),
                              _Labeled(
                                'Gender',
                                _GenderField(
                                  value: _gender,
                                  options: _genders,
                                  onChanged: (v) => setState(() => _gender = v ?? ''),
                                ),
                              ),
                            ],
                          ),
                          _Section(
                            title: 'Location',
                            children: [
                              _Labeled('City', AppTextField(label: 'City', controller: _city)),
                              _Labeled(
                                'Neighbourhood',
                                AppTextField(label: 'Neighbourhood', controller: _area),
                              ),
                            ],
                          ),
                          _Section(
                            title: 'Profile photo',
                            children: [
                              _Labeled(
                                'Photo URL',
                                AppTextField(
                                  label: 'https://...',
                                  hint:
                                      'Paste a link to an image (there is no file upload yet). Leave blank to use your initial.',
                                  controller: _photo,
                                  keyboardType: TextInputType.url,
                                  validator: _validatePhoto,
                                ),
                              ),
                            ],
                          ),
                          _Section(
                            title: 'Notifications',
                            children: [
                              CheckboxListTile(
                                value: _notifyNearby,
                                onChanged: (v) => setState(() => _notifyNearby = v ?? false),
                                activeColor: FoodColors.brown,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity: ListTileControlAffinity.leading,
                                title: const Text('New restaurants near me'),
                              ),
                              CheckboxListTile(
                                value: _notifyWeekly,
                                onChanged: (v) => setState(() => _notifyWeekly = v ?? false),
                                activeColor: FoodColors.brown,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity: ListTileControlAffinity.leading,
                                title: const Text('Weekly picks by email'),
                              ),
                            ],
                          ),
                          if (_error != null) ...[
                            MessageBox(text: _error!, isError: true),
                            const SizedBox(height: 12),
                          ],
                          FoodButton(label: 'Save changes', busy: _busy, onPressed: _busy ? null : _save),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: displayFont(size: 20, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final c in children) ...[c, const SizedBox(height: 12)],
        ],
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.child);

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ),
        child,
      ],
    );
  }
}

class _DobField extends StatelessWidget {
  const _DobField({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: label == 'Select date' ? FoodColors.mute : FoodColors.espresso,
              ),
            ),
          ),
          const Icon(Icons.calendar_today_outlined, size: 19, color: FoodColors.espresso),
        ],
      ),
    );
  }
}

class _GenderField extends StatelessWidget {
  const _GenderField({required this.value, required this.options, required this.onChanged});

  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c, width: w),
        );
    return DropdownButtonFormField<String>(
      value: value.isEmpty ? null : value,
      isExpanded: true,
      icon: const Icon(Icons.expand_more, color: FoodColors.espresso),
      dropdownColor: FoodColors.cream,
      borderRadius: BorderRadius.circular(16),
      decoration: InputDecoration(
        hintText: 'Select gender',
        hintStyle: const TextStyle(color: FoodColors.mute, fontWeight: FontWeight.w500),
        filled: true,
        fillColor: FoodColors.cream,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: border(FoodColors.line),
        enabledBorder: border(FoodColors.line),
        focusedBorder: border(FoodColors.brown, 1.6),
      ),
      items: [for (final o in options) DropdownMenuItem(value: o, child: Text(o))],
      onChanged: onChanged,
    );
  }
}
