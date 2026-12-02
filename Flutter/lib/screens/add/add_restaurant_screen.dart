import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_client.dart';
import '../../core/app_services.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/sign_in_required.dart';

/// "Add a Restaurant" — matches the design: dashed photo box, three fields, submit.
class AddRestaurantScreen extends StatelessWidget {
  const AddRestaurantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _hours = TextEditingController();
  final _description = TextEditingController();
  final _email = TextEditingController();

  List<CategoryCount> _categories = const [];
  String? _cuisine;
  final List<XFile> _photos = [];
  double? _lat;
  double? _lng;
  bool _locating = false;
  bool _submitting = false;
  String _progress = '';

  @override
  void initState() {
    super.initState();
    restaurantRepository.categories().then((list) {
      if (mounted) setState(() => _categories = list);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    for (final c in [_name, _address, _phone, _hours, _description, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickPhotos() async {
    final remaining = _maxPhotos - _photos.length;
    if (remaining <= 0) {
      _snack('You can add up to $_maxPhotos photos.');
      return;
    }
    final picked = await ImagePicker().pickMultiImage(limit: remaining);
    if (picked.isEmpty || !mounted) return;
    setState(() => _photos.addAll(picked.take(remaining)));
  }

  Future<void> _useLocation() async {
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _snack('Location permission is needed to place the restaurant on the map.');
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) {
        setState(() {
          _lat = position.latitude;
          _lng = position.longitude;
        });
      }
    } catch (_) {
      _snack('Could not get your location. Try again.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  String? _nullIfEmpty(String text) => text.trim().isEmpty ? null : text.trim();

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_cuisine == null) {
      _snack('Choose a cuisine.');
      return;
    }
    if (_lat == null || _lng == null) {
      _snack('Tap "Use my current location" so the restaurant can be placed on the map.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final urls = <String>[];
      for (var i = 0; i < _photos.length; i++) {
        setState(() => _progress = 'Uploading photo ${i + 1} of ${_photos.length}…');
        urls.add(await uploadService.uploadImage(_photos[i]));
      }

      setState(() => _progress = 'Sending for review…');
      final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
      await restaurantRepository.createSubmission({
        'name': _name.text.trim(),
        'category': _cuisine,
        'cuisine': _cuisine,
        'address': _address.text.trim(),
        'lat': _lat,
        'lng': _lng,
        'phone': digits.isEmpty ? null : digits,
        'hours': _nullIfEmpty(_hours.text),
        'description': _nullIfEmpty(_description.text),
        'business_email': _nullIfEmpty(_email.text),
        'images': urls,
      });

      if (!mounted) return;
      _formKey.currentState?.reset();
      for (final c in [_name, _address, _phone, _hours, _description, _email]) {
        c.clear();
      }
      setState(() {
        _photos.clear();
        _cuisine = null;
        _lat = null;
        _lng = null;
      });
      _snack('Thanks! Your restaurant is waiting for review.');
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() {
        _submitting = false;
        _progress = '';
      });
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
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('Add a Restaurant', style: displayFont(size: 28, weight: FontWeight.w700)),
          const SizedBox(height: 18),
          _photoArea(),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: _decoration('Restaurant Name', Icons.storefront_outlined),
            validator: (v) => (v == null || v.trim().length < 2) ? 'Enter the restaurant name' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _cuisine,
            isExpanded: true,
            decoration: _decoration('Cuisine (e.g., Biryani, Italian)', Icons.restaurant_menu_outlined),
            items: [
              for (final c in _categories) DropdownMenuItem(value: c.name, child: Text(c.name)),
              const DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (v) => setState(() => _cuisine = v),
            validator: (v) => v == null ? 'Choose a cuisine' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _address,
            minLines: 3,
            maxLines: 4,
            decoration: _decoration('Address', Icons.place_outlined),
            validator: (v) => (v == null || v.trim().length < 5) ? 'Enter the address' : null,
          ),
          const SizedBox(height: 12),
          _locationRow(),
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
                decoration: _decoration('Opening hours (e.g., 11 AM – 11 PM)', Icons.schedule_outlined),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration('Business email', Icons.mail_outline),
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

  Widget _photoArea() {
    return InkWell(
      onTap: _pickPhotos,
      borderRadius: BorderRadius.circular(20),
      child: CustomPaint(
        painter: const _DashedBorderPainter(),
        child: Container(
          height: 150,
          width: double.infinity,
          padding: const EdgeInsets.all(12),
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
      ),
    );
  }

  Widget _locationRow() {
    final set = _lat != null && _lng != null;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _locating ? null : _useLocation,
            icon: _locating
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(set ? Icons.check_circle : Icons.my_location, color: FoodColors.brown),
            label: Text(set ? 'Location set' : 'Use my current location'),
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = FoodColors.beige
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + 6, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
