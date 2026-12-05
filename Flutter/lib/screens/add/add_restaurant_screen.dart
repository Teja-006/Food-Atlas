
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../../widgets/notice_panel.dart';
import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/dashed_box.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/sign_in_required.dart';
import '../../widgets/soft_card.dart';
import '../../widgets/verify_email_notice.dart';
import 'location_picker_screen.dart';

/// A photo chosen on this device.
class _Photo {
  _Photo(this.file, this.bytes);

  final XFile file;
  final Uint8List bytes;
  String? url;
}

class AddRestaurantScreen extends StatelessWidget {
  const AddRestaurantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.data == null) {
              return const Column(
                children: [
                  ScreenHeader(title: 'Add a Restaurant'),
                  Expanded(
                    child: SignInRequired(
                      icon: Icons.add_business_outlined,
                      title: 'Add a restaurant',
                      message:
                          'Sign in to share a place with the Food Atlas community.',
                    ),
                  ),
                ],
              );
            }

            return const _AddForm();
          },
        ),
      ),
    );
  }
}

class _AddForm extends StatefulWidget {
  const _AddForm();

  @override
  State<_AddForm> createState() => _AddFormState();
}

class _AddFormState extends State<_AddForm> {
  static const int _maxPhotos = 5;

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _name = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _hours = TextEditingController();
  final _email = TextEditingController();
  final _zomato = TextEditingController();
  final _swiggy = TextEditingController();

  final Set<String> _selectedCategories = {'Other'};

  LatLng? _location;

  final List<_Photo> _photos = [];
  _Photo? _menu;

  List<String> _categories = const ['Other'];

  bool _busy = false;
  String? _status;
  String? _error;
  bool _needsVerify = false;
  String? _sentMessage;

  @override
  void initState() {
    super.initState();

    _needsVerify =
        !(FirebaseAuth.instance.currentUser?.emailVerified ?? false);

    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _address.dispose();
    _phone.dispose();
    _hours.dispose();
    _email.dispose();
    _zomato.dispose();
    _swiggy.dispose();

    super.dispose();
  }

  // Load available categories from the backend.
  Future<void> _loadCategories() async {
    try {
      final list = await restaurantRepository.categories();

      final names = list
          .map((category) => category.name.trim())
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

      if (!names.contains('Other')) {
        names.add('Other');
      }

      if (!mounted) return;

      setState(() {
        _categories = names;

        _selectedCategories.removeWhere(
          (category) => !names.contains(category),
        );

        if (_selectedCategories.isEmpty) {
          _selectedCategories.add('Other');
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _categories = const ['Other'];
      });

      debugPrint('Failed to load categories: $e');
    }
  }

  // Category request dialog.
  // Requests are not persisted until a backend endpoint is implemented.
  Future<void> _showCategoryRequestDialog() async {
    final controller = TextEditingController();

    final category = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: FoodColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Request a new category',
            style: displayFont(
              size: 20,
              weight: FontWeight.w700,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 60,
            decoration: _decoration(
              'Enter category name',
              Icons.category_outlined,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: FoodColors.brown,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final value = controller.text.trim();

                if (value.length < 2) return;

                Navigator.pop(dialogContext, value);
              },
              child: const Text('Submit request'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (category == null || !mounted) return;

    showFoodSnack(
      context,
      'Category request feature needs backend connection.',
    );
  }

  // Pick restaurant photos.
  Future<void> _pickPhotos() async {
    final room = _maxPhotos - _photos.length;

    if (room <= 0) {
      showFoodSnack(
        context,
        'You can add up to $_maxPhotos photos.',
      );
      return;
    }

    final picked = await _picker.pickMultiImage(
      maxWidth: 1600,
      imageQuality: 82,
    );

    if (picked.isEmpty) return;

    final added = <_Photo>[];

    for (final file in picked.take(room)) {
      added.add(
        _Photo(
          file,
          await file.readAsBytes(),
        ),
      );
    }

    if (!mounted) return;

    if (picked.length > room) {
      showFoodSnack(
        context,
        'Only $_maxPhotos photos can be added.',
      );
    }

    setState(() {
      _photos.addAll(added);
    });
  }

  // Pick menu image.
  Future<void> _pickMenu() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1800,
      imageQuality: 82,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();

    if (!mounted) return;

    setState(() {
      _menu = _Photo(file, bytes);
    });
  }

  // Pick restaurant location.
  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initial: _location,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _location = result;
      });
    }
  }

  // Build submission body.
  Map<String, dynamic> _body(
    List<String> imageUrls,
    String? menuUrl,
  ) {
    final email = _email.text.trim();
    final zomato = _zomato.text.trim();
    final swiggy = _swiggy.text.trim();

    return {
      'name': _name.text.trim(),
      'description': _description.text.trim(),

      // Multiple categories are sent as an array.
      'category': _selectedCategories.toList(),

      'lat': _location!.latitude,
      'lng': _location!.longitude,
      'address': _address.text.trim(),
      'phone': _phone.text.trim(),
      'hours': _hours.text.trim(),
      'images': imageUrls,

      if (menuUrl != null) 'menu_image': menuUrl,
      if (email.isNotEmpty) 'business_email': email,
      if (zomato.isNotEmpty) 'zomato_url': zomato,
      if (swiggy.isNotEmpty) 'swiggy_url': swiggy,
    };
  }

  // Submit restaurant.
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedCategories.isEmpty) {
      setState(() {
        _error = 'Select at least one category.';
      });
      return;
    }

    if (_location == null) {
      setState(() {
        _error = 'Pick the restaurant location on the map.';
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });

    try {
      final toUpload = [
        ..._photos,
        if (_menu != null) _menu!,
      ];

      for (var i = 0; i < toUpload.length; i++) {
        final photo = toUpload[i];

        if (photo.url == null) {
          setState(() {
            _status =
                'Uploading photo ${i + 1} of ${toUpload.length}…';
          });

          photo.url = await uploadService.uploadImage(
            photo.file,
          );
        }
      }

      setState(() {
        _status = 'Sending for review…';
      });

      final message = await submissionRepository.submit(
        _body(
          [
            for (final photo in _photos) photo.url!,
          ],
          _menu?.url,
        ),
      );

      if (!mounted) return;

      setState(() {
        _sentMessage = message;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        if (e.statusCode == 403) {
          _needsVerify = true;
        } else {
          _error = e.message;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Something went wrong. Please try again.';
      });

      debugPrint('Restaurant submission error: $e');
    }

    if (!mounted) return;

    setState(() {
      _busy = false;
      _status = null;
    });
  }

  // Reset form after successful submission.
  void _reset() {
    _name.clear();
    _description.clear();
    _address.clear();
    _phone.clear();
    _hours.clear();
    _email.clear();
    _zomato.clear();
    _swiggy.clear();

    setState(() {
      _selectedCategories
        ..clear()
        ..add('Other');

      _location = null;
      _photos.clear();
      _menu = null;
      _sentMessage = null;
      _error = null;
      _status = null;
    });
  }

  String? _optionalEmail(String? value) {
    final text = (value ?? '').trim();

    return text.isEmpty ? null : Validators.email(text);
  }

  String? _optionalUrl(String? value) {
    final text = (value ?? '').trim();

    if (text.isEmpty) return null;

    final uri = Uri.tryParse(text);

    final valid = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;

    return valid ? null : 'Enter a link starting with https://';
  }

  @override
  Widget build(BuildContext context) {
    if (_sentMessage != null) {
      return _Success(
        message: _sentMessage!,
        onAnother: _reset,
      );
    }

    return Column(
      children: [
        const ScreenHeader(
          title: 'Add a Restaurant',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_needsVerify) ...[
                        VerifyEmailNotice(
                          onVerified: () {
                            setState(() {
                              _needsVerify = false;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      _title(
                        'Photos',
                        'Up to $_maxPhotos. The first one is the cover.',
                      ),

                      _photoGrid(),

                      const SizedBox(height: 22),

                      _title('Basics'),

                      AppTextField(
                        label: 'Restaurant name',
                        icon: Icons.storefront_outlined,
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          return (value ?? '').trim().length < 2
                              ? 'Enter the restaurant name'
                              : null;
                        },
                      ),

                      const SizedBox(height: 12),

                      _categorySelector(),

                      const SizedBox(height: 12),

                      // Cuisine field removed.

                      AppTextField(
                        label: 'Description (optional)',
                        icon: Icons.notes_outlined,
                        controller: _description,
                        maxLines: 3,
                      ),

                      const SizedBox(height: 22),

                      _title('Location'),

                      AppTextField(
                        label: 'Address',
                        icon: Icons.place_outlined,
                        controller: _address,
                        maxLines: 2,
                        keyboardType: TextInputType.streetAddress,
                      ),

                      const SizedBox(height: 12),

                      SoftCard(
                        onTap: _busy ? null : _pickLocation,
                        radius: 18,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _location == null
                                  ? Icons.add_location_alt_outlined
                                  : Icons.check_circle,
                              color: _location == null
                                  ? FoodColors.espresso
                                  : FoodColors.success,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _location == null
                                    ? 'Pick location on map'
                                    : 'Location set (${_location!.latitude.toStringAsFixed(4)}, ${_location!.longitude.toStringAsFixed(4)})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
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

                      const SizedBox(height: 22),

                      _title('Details (optional)'),

                      AppTextField(
                        label: 'Phone (10 digits)',
                        icon: Icons.call_outlined,
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          final text = (value ?? '').trim();

                          if (text.isEmpty) return null;

                          return RegExp(r'^\d{10}$').hasMatch(text)
                              ? null
                              : 'Phone number must be exactly 10 digits';
                        },
                      ),

                      const SizedBox(height: 12),

                      AppTextField(
                        label:
                            'Opening hours (e.g. 11:00 AM – 11:00 PM)',
                        icon: Icons.schedule_outlined,
                        controller: _hours,
                      ),

                      const SizedBox(height: 14),

                      AppTextField(
                        label: 'Business email',
                        icon: Icons.mail_outline,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        validator: _optionalEmail,
                      ),

                      const SizedBox(height: 12),

                      AppTextField(
                        label: 'Zomato link',
                        icon: Icons.link,
                        controller: _zomato,
                        keyboardType: TextInputType.url,
                        validator: _optionalUrl,
                      ),

                      const SizedBox(height: 12),

                      AppTextField(
                        label: 'Swiggy link',
                        icon: Icons.link,
                        controller: _swiggy,
                        keyboardType: TextInputType.url,
                        validator: _optionalUrl,
                      ),

                      const SizedBox(height: 14),

                      _menuPicker(),

                      const SizedBox(height: 22),

                      if (_error != null) ...[
                        MessageBox(
                          text: _error!,
                          isError: true,
                        ),
                        const SizedBox(height: 12),
                      ],

                      if (_status != null) ...[
                        Center(
                          child: Text(
                            _status!,
                            style: TextStyle(
                              color: FoodColors.mute,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      FoodButton(
                        label: 'Submit for Review',
                        busy: _busy,
                        onPressed: _busy ? null : _submit,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'New places are checked by our team before they appear on Food Atlas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: FoodColors.mute,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Multi-select category chips.
  Widget _categorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: displayFont(
            size: 16,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Select all categories that describe this restaurant.',
          style: TextStyle(
            color: FoodColors.mute,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: FoodColors.cream,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: FoodColors.line,
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in _categories)
                FilterChip(
                  label: Text(category),
                  selected: _selectedCategories.contains(category),
                  onSelected: _busy
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected) {
                              _selectedCategories.add(category);
                            } else {
                              _selectedCategories.remove(category);
                            }
                          });
                        },
                  selectedColor:
                      FoodColors.brown.withOpacity(0.16),
                  checkmarkColor: FoodColors.brown,
                  labelStyle: TextStyle(
                    color: _selectedCategories.contains(category)
                        ? FoodColors.brown
                        : FoodColors.espresso,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: FoodColors.line,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ActionChip(
                label: const Text('+ Request a new category'),
                onPressed:
                    _busy ? null : _showCategoryRequestDialog,
                backgroundColor: FoodColors.cream,
                side: BorderSide(
                  color: FoodColors.line,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _title(String text, [String? subtitle]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: displayFont(
              size: 20,
              weight: FontWeight.w700,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: TextStyle(
                color: FoodColors.mute,
                fontSize: 12.5,
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _decoration(
    String hint,
    IconData icon,
  ) {
    OutlineInputBorder border(
      Color color, [
      double width = 1,
    ]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: color,
          width: width,
        ),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: FoodColors.mute,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(
        icon,
        color: FoodColors.espresso,
        size: 21,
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
    );
  }

  Widget _thumb(
    Uint8List bytes,
    VoidCallback onRemove, {
    bool cover = false,
  }) {
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
              ),
            ),
          ),

          if (cover)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.o(0.55),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'Cover',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ),

          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: _busy ? null : onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: Colors.black.o(0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoGrid() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < _photos.length; i++)
          _thumb(
            _photos[i].bytes,
            () {
              setState(() {
                _photos.removeAt(i);
              });
            },
            cover: i == 0,
          ),

        if (_photos.length < _maxPhotos)
          SizedBox(
            width: 88,
            height: 88,
            child: DashedBox(
              onTap: _busy ? null : _pickPhotos,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      color: FoodColors.brown,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Add',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _menuPicker() {
    final menu = _menu;

    if (menu != null) {
      return Row(
        children: [
          _thumb(
            menu.bytes,
            () {
              setState(() {
                _menu = null;
              });
            },
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Menu photo added',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    return OutlinedButton.icon(
      onPressed: _busy ? null : _pickMenu,
      icon: const Icon(
        Icons.menu_book_outlined,
        size: 19,
      ),
      label: const Text('Add a menu photo (optional)'),
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({
    required this.message,
    required this.onAnother,
  });

  final String message;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ScreenHeader(
          title: 'Add a Restaurant',
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 64,
                    color: FoodColors.success,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Sent for review',
                    style: displayFont(
                      size: 26,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: FoodColors.mute,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 26),
                  FoodButton(
                    label: 'View my contributions',
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(
                        AppRoutes.myContributions,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: onAnother,
                    child: const Text('Add another place'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
