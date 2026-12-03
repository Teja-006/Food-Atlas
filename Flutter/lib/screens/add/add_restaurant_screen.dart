import 'package:flutter/material.dart';

import '../../core/app_services.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/restaurant.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/dashed_box.dart';
import '../../widgets/form_parts.dart';
import '../../widgets/notice_panel.dart';
import '../../widgets/screen_header.dart';

/// Add a Restaurant form.
///
/// The form, validation and cuisine list (real categories from the API) are
/// ready. Submitting and uploading photos need backend endpoints that do not
/// exist in the current API client (it has no POST), so the final step tells
/// the user plainly that nothing was sent.
class AddRestaurantScreen extends StatefulWidget {
  const AddRestaurantScreen({super.key});

  @override
  State<AddRestaurantScreen> createState() => _AddRestaurantScreenState();
}

class _AddRestaurantScreenState extends State<AddRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  String? _cuisine;
  List<CategoryCount> _categories = const [];
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await restaurantRepository.categories();
      if (mounted) setState(() => _categories = list);
    } catch (_) {
      // The dropdown simply stays empty.
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _message =
          'Thanks! Restaurant submissions are not connected yet, so nothing was sent. Your details are still here.';
    });
  }

  InputDecoration _dropdownDecoration() {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: 'Cuisine (e.g., Biryani, Italian)',
      hintStyle: const TextStyle(color: FoodColors.mute, fontWeight: FontWeight.w500),
      prefixIcon: const Icon(Icons.location_on_outlined, color: FoodColors.espresso, size: 21),
      filled: true,
      fillColor: FoodColors.cream,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(FoodColors.line),
      enabledBorder: border(FoodColors.line),
      focusedBorder: border(FoodColors.brown, 1.6),
      errorBorder: border(FoodColors.danger),
      focusedErrorBorder: border(FoodColors.danger, 1.6),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Add a Restaurant'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DashedBox(
                            onTap: () =>
                                showFoodSnack(context, 'Photo upload is coming soon.'),
                            child: const SizedBox(
                              height: 130,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate_outlined,
                                      size: 34, color: FoodColors.brown),
                                  SizedBox(height: 8),
                                  Text('Add Photos',
                                      style: TextStyle(fontWeight: FontWeight.w800)),
                                  SizedBox(height: 2),
                                  Text('(up to 5)',
                                      style: TextStyle(color: FoodColors.mute, fontSize: 12.5)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          AppTextField(
                            label: 'Restaurant Name',
                            icon: Icons.storefront_outlined,
                            controller: _name,
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v ?? '').trim().length < 2
                                ? 'Enter the restaurant name'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            value: _cuisine,
                            isExpanded: true,
                            icon: const Icon(Icons.expand_more, color: FoodColors.espresso),
                            decoration: _dropdownDecoration(),
                            borderRadius: BorderRadius.circular(16),
                            dropdownColor: FoodColors.cream,
                            items: [
                              for (final c in _categories)
                                DropdownMenuItem(value: c.name, child: Text(c.name)),
                            ],
                            onChanged: (v) => setState(() => _cuisine = v),
                            validator: (v) => v == null ? 'Choose a cuisine' : null,
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Address',
                            icon: Icons.place_outlined,
                            controller: _address,
                            maxLines: 3,
                            keyboardType: TextInputType.streetAddress,
                            validator: (v) => (v ?? '').trim().length < 5
                                ? 'Enter the address'
                                : null,
                          ),
                          const SizedBox(height: 20),
                          if (_message != null) ...[
                            MessageBox(text: _message!, isError: false),
                            const SizedBox(height: 14),
                          ],
                          FoodButton(label: 'Submit for Review', onPressed: _submit),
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
