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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? FoodColors.darkText : FoodColors.espresso;
    final muted = dark ? FoodColors.darkMuted : FoodColors.mute;
    final border = dark ? FoodColors.darkLine : FoodColors.line;
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: widget.isPassword && _hidden,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: foreground),
      decoration: InputDecoration(
        hintText: widget.label,
        hintStyle: TextStyle(color: muted, fontWeight: FontWeight.w500),
        helperText: widget.hint,
        helperMaxLines: 2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        prefixIcon: widget.icon == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Icon(widget.icon, color: foreground.o(0.75), size: 21),
              ),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _hidden ? 'Show password' : 'Hide password',
                icon: Icon(
                  _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: foreground.o(0.75),
                  size: 21,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
        filled: true,
        fillColor: dark ? FoodColors.darkCard : FoodColors.cream,
        border: _border(border),
        enabledBorder: _border(border),
        focusedBorder: _border(dark ? FoodColors.caramel : FoodColors.brown, width: 1.6),
        errorBorder: _border(FoodColors.danger),
        focusedErrorBorder: _border(FoodColors.danger, width: 1.6),
      ),
    );
  }
}
