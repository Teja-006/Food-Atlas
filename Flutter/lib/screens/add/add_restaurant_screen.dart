import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/map_pin.dart';
import '../../widgets/sign_in_required.dart';

/// Cuisines every user can pick, even on an empty database.
const _baseCuisines = [
  'Indian', 'Biryani', 'Chinese', 'Italian', 'Continental', 'Mediterranean', 'Japanese',
  'Thai', 'Mexican', 'Arabic', 'Fast Food', 'Street Food', 'Cafe', 'Desserts', 'Bakery',
  'Healthy',
];

const _requestOption = 'Request a new cuisine';

/// "Add a Restaurant": photos, name, cuisine, address, a pin placed on the map, submit.
class AddRestaurantScreen extends StatelessWidget {
  const AddRestaurantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoodColors.ivory,
      appBar: AppBar(
        backgroundColor: FoodColors.ivory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back, color: FoodColors.espresso),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.data == null) {
              return const SignInRequired(
                icon: Icons.add_location_alt_outlined,
                title: 'Add a restaurant',
                message: 'Sign in to suggest a restaurant. An admin reviews every suggestion.',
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
  static const _maxPhotos = 5;

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _requestedCuisine = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _hours = TextEditingController();
  final _description = TextEditingController();

  /// Built-in cuisines plus any already in the database. Filled in by [_loadCuisines].
  List<String> _cuisineNames = List.of(_baseCuisines);

  String? _cuisine;
  final List<XFile> _photos = [];

  // The map pin. It starts in central Hyderabad and must be moved by the user.
  LatLng _pin = hyderabad;
  bool _pinned = false;

  bool _submitting = false;
  String _progress = '';

  @override
  void initState() {
    super.initState();
    _loadCuisines();
  }

  @override
  void dispose() {
    for (final c in [_name, _requestedCuisine, _address, _phone, _hours, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Adds cuisines from the database to the list, without duplicates.
  Future<void> _loadCuisines() async {
    try {
      final list = await restaurantRepository.categories();
      final names = <String>{..._baseCuisines, ...list.map((c) => c.name)}.toList();
      if (mounted) setState(() => _cuisineNames = names);
    } catch (_) {
      // The built-in list still works if the request fails.
    }
  }

  void _snack(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), action: action),
    );
  }

  bool get _requesting => _cuisine == _requestOption;

  /// The cuisine that will be sent. A requested name that already exists keeps the
  /// existing spelling, so "biryani" and "Biryani" don't become two cuisines.
  String get _cuisineValue {
    if (_requesting) {
      final typed = _requestedCuisine.text.trim();
      for (final name in _cuisineNames) {
        if (name.toLowerCase() == typed.toLowerCase()) return name;
      }
      return typed;
    }
    return _cuisine ?? '';
  }

  Future<void> _pickPhotos() async {
    final remaining = _maxPhotos - _photos.length;
    if (remaining <= 0) {
      _snack('You can add up to $_maxPhotos photos.');
      return;
    }
    try {
      final picked = await ImagePicker().pickMultiImage(limit: remaining);
      if (picked.isEmpty || !mounted) return;
      setState(() => _photos.addAll(picked.take(remaining)));
    } catch (_) {
      _snack('Could not open the photo picker. Try again.');
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_cuisineValue.isEmpty) {
      _snack('Choose a cuisine.');
      return;
    }
    if (!_pinned) {
      _snack('Move the map so the pin sits on the restaurant.');
      return;
    }

    setState(() {
      _submitting = true;
      _progress = '';
    });

    try {
      var urls = <String>[];
      if (_photos.isNotEmpty) {
        setState(() => _progress = 'Uploading ${_photos.length} photo(s)…');
        urls = await uploadService.uploadImages(_photos);
      }

      setState(() => _progress = 'Sending for review…');

      // Only send values the server accepts. Empty optional fields are left out.
      final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
      final body = <String, dynamic>{
        'name': _name.text.trim(),
        'cuisine': _cuisineValue,
        'category': _cuisineValue,
        'address': _address.text.trim(),
        'lat': _pin.latitude,
        'lng': _pin.longitude,
        'images': urls,
      };
      if (digits.isNotEmpty) body['phone'] = digits;
      if (_hours.text.trim().isNotEmpty) body['hours'] = _hours.text.trim();
      if (_description.text.trim().isNotEmpty) body['description'] = _description.text.trim();

      await restaurantRepository.createSubmission(body);

      if (!mounted) return;
      _formKey.currentState?.reset();
      for (final c in [_name, _requestedCuisine, _address, _phone, _hours, _description]) {
        c.clear();
      }
      setState(() {
        _photos.clear();
        _cuisine = null;
        _pinned = false;
        _pin = hyderabad;
      });
      _snack(
        _requesting
            ? 'Thanks! Your restaurant and the new cuisine are waiting for review.'
            : 'Thanks! Your restaurant is waiting for review.',
      );
    } on ApiException catch (e) {
      if (e.statusCode == 403) {
        _snack(
          e.message,
          action: SnackBarAction(
            label: 'Resend email',
            onPressed: () => FirebaseAuth.instance.currentUser?.sendEmailVerification(),
          ),
        );
      } else {
        _snack(e.message);
      }
    } catch (_) {
      _snack('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
          _progress = '';
        });
      }
    }
  }

  InputDecoration _decoration(String hint, IconData icon) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: FoodColors.line),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: FoodColors.mute),
      prefixIcon: Icon(icon, color: FoodColors.mute),
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: const BorderSide(color: FoodColors.brown)),
      errorBorder: border.copyWith(borderSide: const BorderSide(color: FoodColors.danger)),
      focusedErrorBorder: border.copyWith(borderSide: const BorderSide(color: FoodColors.danger)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text('Add a Restaurant', style: displayFont(size: 28, weight: FontWeight.w700)),
          const SizedBox(height: 18),
          _photoArea(),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: _decoration('Restaurant Name', Icons.storefront_outlined),
            validator: (v) =>
                (v == null || v.trim().length < 2) ? 'Enter the restaurant name' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _cuisine,
            isExpanded: true,
            decoration: _decoration('Cuisine', Icons.restaurant_menu_outlined),
            items: [
              for (final c in _cuisineNames) DropdownMenuItem(value: c, child: Text(c)),
              const DropdownMenuItem(
                value: _requestOption,
                child: Text('+ Request a new cuisine'),
              ),
            ],
            onChanged: (v) => setState(() => _cuisine = v),
            validator: (v) => v == null ? 'Choose a cuisine' : null,
          ),
          if (_requesting) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _requestedCuisine,
              decoration: _decoration('Name the cuisine you want added', Icons.edit_outlined),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Name the cuisine' : null,
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6, left: 4),
              child: Text(
                'An admin reviews it with the restaurant. Once approved, it appears in the list.',
                style: TextStyle(color: FoodColors.mute, fontSize: 12.5),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _address,
            minLines: 2,
            maxLines: 3,
            decoration: _decoration('Address', Icons.place_outlined),
            validator: (v) => (v == null || v.trim().length < 5) ? 'Enter the address' : null,
          ),
          const SizedBox(height: 14),
          const Text('Pin the restaurant on the map',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          _locationPicker(),
          const SizedBox(height: 12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('More details (optional)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            children: [
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Phone (10 digits)', Icons.call_outlined),
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                  if (digits.isEmpty || digits.length == 10) return null;
                  return 'Enter a 10-digit phone number';
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hours,
                decoration:
                    _decoration('Opening hours (e.g., 11 AM – 11 PM)', Icons.schedule_outlined),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                minLines: 2,
                maxLines: 4,
                decoration: _decoration('About this place', Icons.notes_outlined),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_submitting && _progress.isNotEmpty) ...[
            Text(_progress, style: const TextStyle(color: FoodColors.mute)),
            const SizedBox(height: 10),
          ],
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                  )
                : const Text('Submit for Review'),
          ),
        ],
      ),
    );
  }

  Widget _locationPicker() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(target: _pin, zoom: 16),
              onCameraMove: (position) {
                // Only the first move needs a rebuild; later moves just update the value.
                _pin = position.target;
                if (!_pinned) setState(() => _pinned = true);
              },
              zoomControlsEnabled: true,
              mapToolbarEnabled: false,
              myLocationButtonEnabled: false,
              compassEnabled: false,
            ),
            // The pin stays in the middle; the map moves under it.
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Icon(Icons.location_on, size: 44, color: FoodColors.brown),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _pinned
                      ? 'Pin placed. Move the map to adjust it.'
                      : 'Drag the map until the pin is on the restaurant.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoArea() {
    return InkWell(
      onTap: _submitting ? null : _pickPhotos,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 150,
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: FoodColors.sand,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: FoodColors.beige, width: 1.6),
        ),
        child: _photos.isEmpty
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, color: FoodColors.brown, size: 30),
                  SizedBox(height: 8),
                  Text('Add Photos', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 2),
                  Text('(up to 5)', style: TextStyle(color: FoodColors.mute, fontSize: 13)),
                ],
              )
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _photos.length; i++)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 72,
                            height: 72,
                            child: Image.network(_photos[i].path, fit: BoxFit.cover),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => setState(() => _photos.removeAt(i)),
                            child: const CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, size: 12, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
      ),
    );
  }
}