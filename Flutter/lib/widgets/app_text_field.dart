import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Soft rounded input with a leading icon. The [label] is shown as the
/// placeholder (as in the design); [hint] becomes small helper text below.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.icon,
    this.keyboardType,
    this.validator,
    this.isPassword = false,
    this.textInputAction,
    this.maxLines = 1,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final IconData? icon;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final bool isPassword;
  final TextInputAction? textInputAction;
  final int maxLines;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: widget.isPassword && _hidden,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      decoration: InputDecoration(
        hintText: widget.label,
        hintStyle: const TextStyle(color: FoodColors.mute, fontWeight: FontWeight.w500),
        helperText: widget.hint,
        helperMaxLines: 2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        prefixIcon: widget.icon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(widget.icon, color: FoodColors.espresso.o(0.75), size: 21),
              ),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _hidden ? 'Show password' : 'Hide password',
                icon: Icon(
                  _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: FoodColors.espresso.o(0.75),
                  size: 21,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
        filled: true,
        fillColor: FoodColors.cream,
        border: _border(FoodColors.line),
        enabledBorder: _border(FoodColors.line),
        focusedBorder: _border(FoodColors.brown, width: 1.6),
        errorBorder: _border(FoodColors.danger),
        focusedErrorBorder: _border(FoodColors.danger, width: 1.6),
      ),
    );
  }
}
