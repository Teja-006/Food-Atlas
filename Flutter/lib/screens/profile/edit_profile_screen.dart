
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_services.dart';
import '../../core/profile_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/upload_service.dart';
import '../../data/models/user_profile.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/soft_card.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _genders = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _uploadService = UploadService();

  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _phone;
  late final TextEditingController _city;
  late final TextEditingController _area;

  XFile? _selectedImage;
  Uint8List? _imageBytes;

  String _photoUrl = '';
  String _photoPublicId = '';
  String _dob = '';
  String _gender = '';

  bool _notifyNearby = true;
  bool _notifyWeekly = false;
  bool _busy = false;
  bool _uploading = false;

  String? _error;

  @override
  void initState() {
    super.initState();

    final p = profileStore.profile;
    final user = FirebaseAuth.instance.currentUser;

    _name = TextEditingController(
      text: p.fullName.isNotEmpty ? p.fullName : (user?.displayName ?? ''),
    );
    _username = TextEditingController(text: p.username);
    _phone = TextEditingController(text: p.phone);
    _city = TextEditingController(text: p.city);
    _area = TextEditingController(text: p.neighbourhood);

    _photoUrl = p.photoUrl.isNotEmpty
        ? p.photoUrl
        : (user?.photoURL ?? '');

    _photoPublicId = p.photoPublicId;

    _dob = p.dateOfBirth;
    _gender = _genders.contains(p.gender) ? p.gender : '';
    _notifyNearby = p.notifyNearby;
    _notifyWeekly = p.notifyWeekly;
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _phone.dispose();
    _city.dispose();
    _area.dispose();
    super.dispose();
  }

  String get _dobLabel {
    final d = DateTime.tryParse(_dob);
    if (d == null) return 'Select date';

    return '${d.day.toString().padLeft(2, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.year}';
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_dob) ??
        DateTime(now.year - 20, now.month, now.day);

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

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImage = file;
        _imageBytes = bytes;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Could not select the image. Please try again.';
        });
      }
    }
  }

  String? _validatePhone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;

    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');

    return digits.length < 7 || digits.length > 15
        ? 'Enter a valid phone number'
        : null;
  }

  Widget _photoPreview(User? user) {
    Widget image;

    if (_imageBytes != null) {
      image = Image.memory(
        _imageBytes!,
        width: 112,
        height: 112,
        fit: BoxFit.cover,
      );
    } else if (_photoUrl.isNotEmpty) {
      image = Image.network(
        _photoUrl,
        width: 112,
        height: 112,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _initialAvatar(user),
      );
    } else {
      image = _initialAvatar(user);
    }

    return ClipOval(
      child: SizedBox(
        width: 112,
        height: 112,
        child: image,
      ),
    );
  }

  Widget _initialAvatar(User? user) {
    final name = _name.text.trim();
    final email = user?.email ?? '';

    final initial = name.isNotEmpty
        ? name[0].toUpperCase()
        : (email.isNotEmpty ? email[0].toUpperCase() : 'F');

    return Container(
      width: 112,
      height: 112,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [FoodColors.brownLight, FoodColors.brown],
        ),
      ),
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 42,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      // Upload the selected profile image first.
      if (_selectedImage != null) {
        setState(() => _uploading = true);

        final uploaded =
            await _uploadService.uploadProfileImage(_selectedImage!);

        _photoUrl = uploaded.url;
        _photoPublicId = uploaded.publicId;

        if (!mounted) return;

        setState(() => _uploading = false);
      }

      // Build the updated profile, including Cloudinary image details.
      final next = UserProfile(
        fullName: _name.text.trim(),
        username: _username.text.trim(),
        phone: _phone.text.trim(),
        dateOfBirth: _dob,
        gender: _gender,
        city: _city.text.trim(),
        neighbourhood: _area.text.trim(),
        photoUrl: _photoUrl,
        photoPublicId: _photoPublicId,
        notifyNearby: _notifyNearby,
        notifyWeekly: _notifyWeekly,
      );

      // Save profile to the existing profile store and MongoDB.
      final outcome = await profileStore.save(next);

      if (!mounted) return;

      Navigator.of(context).pop();

      showFoodSnack(
        context,
        outcome == SaveOutcome.synced
            ? 'Profile and photo saved successfully'
            : 'Saved on this device, but server sync failed. Please try again.',
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _uploading = false;
        });
      }
    }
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
                          Center(
                            child: Column(
                              children: [
                                _photoPreview(user),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _busy ? null : _pickPhoto,
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                  ),
                                  label: const Text('Choose profile photo'),
                                ),
                                if (_selectedImage != null)
                                  const Text(
                                    'New photo selected. Save to upload it.',
                                    style: TextStyle(
                                      color: FoodColors.mute,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),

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
                                      (v ?? '').trim().length < 2
                                          ? 'Enter your name'
                                          : null,
                                ),
                              ),
                              _Labeled(
                                'Username',
                                AppTextField(
                                  label: 'Choose a username',
                                  controller: _username,
                                ),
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
                              _Labeled(
                                'Date of birth',
                                _DobField(
                                  label: _dobLabel,
                                  onTap: _pickDob,
                                ),
                              ),
                              _Labeled(
                                'Gender',
                                _GenderField(
                                  value: _gender,
                                  options: _genders,
                                  onChanged: (v) =>
                                      setState(() => _gender = v ?? ''),
                                ),
                              ),
                            ],
                          ),

                          _Section(
                            title: 'Location',
                            children: [
                              _Labeled(
                                'City',
                                AppTextField(
                                  label: 'City',
                                  controller: _city,
                                ),
                              ),
                              _Labeled(
                                'Neighbourhood',
                                AppTextField(
                                  label: 'Neighbourhood',
                                  controller: _area,
                                ),
                              ),
                            ],
                          ),

                          _Section(
                            title: 'Notifications',
                            children: [
                              CheckboxListTile(
                                value: _notifyNearby,
                                onChanged: _busy
                                    ? null
                                    : (v) => setState(
                                          () => _notifyNearby = v ?? false,
                                        ),
                                activeColor: FoodColors.brown,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                title: const Text(
                                  'New restaurants near me',
                                ),
                              ),
                              CheckboxListTile(
                                value: _notifyWeekly,
                                onChanged: _busy
                                    ? null
                                    : (v) => setState(
                                          () => _notifyWeekly = v ?? false,
                                        ),
                                activeColor: FoodColors.brown,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                title: const Text(
                                  'Weekly picks by email',
                                ),
                              ),
                            ],
                          ),

                          if (_error != null) ...[
                            MessageBox(text: _error!, isError: true),
                            const SizedBox(height: 12),
                          ],

                          if (_uploading) ...[
                            const LinearProgressIndicator(
                              color: FoodColors.brown,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Uploading profile photo...',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                          ],

                          FoodButton(
                            label: _uploading
                                ? 'Uploading...'
                                : 'Save changes',
                            busy: _busy,
                            onPressed: _busy ? null : _save,
                          ),

                          const SizedBox(height: 10),

                          OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => Navigator.of(context).maybePop(),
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
  const _Section({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: displayFont(size: 20, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (final c in children) ...[
            c,
            const SizedBox(height: 12),
          ],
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
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DobField extends StatelessWidget {
  const _DobField({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      radius: 18,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: label == 'Select date'
                    ? FoodColors.mute
                    : FoodColors.espresso,
              ),
            ),
          ),
          const Icon(
            Icons.calendar_today_outlined,
            size: 19,
            color: FoodColors.espresso,
          ),
        ],
      ),
    );
  }
}

class _GenderField extends StatelessWidget {
  const _GenderField({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );

    return DropdownButtonFormField<String>(
      initialValue: value.isEmpty ? null : value,
      isExpanded: true,
      icon: const Icon(
        Icons.expand_more,
        color: FoodColors.espresso,
      ),
      dropdownColor: FoodColors.cream,
      borderRadius: BorderRadius.circular(16),
      decoration: InputDecoration(
        hintText: 'Select gender',
        hintStyle: const TextStyle(
          color: FoodColors.mute,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: FoodColors.cream,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: border(FoodColors.line),
        enabledBorder: border(FoodColors.line),
        focusedBorder: border(FoodColors.brown, 1.6),
      ),
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option,
            child: Text(option),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
