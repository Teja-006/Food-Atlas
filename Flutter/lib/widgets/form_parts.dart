import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Primary call-to-action: brown gradient pill with an optional trailing icon.
class FoodButton extends StatelessWidget {
  const FoodButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? FoodColors.darkAccent : FoodColors.brown;
    final accentLight = dark ? const Color(0xFFE49378) : FoodColors.brownLight;
    return Opacity(
      opacity: onPressed == null && !busy ? 0.55 : 1,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [accentLight, accent],
          ),
          boxShadow: [
            BoxShadow(
              color: accent.o(0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Center(
              child: busy
                  ? const Spinner()
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(icon, color: Colors.white, size: 19),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White pill button for "Continue with ..." options.
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.leading,
    required this.onPressed,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(color: Color(0x0F3B2416), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Material(
        color: dark ? FoodColors.darkCard : Colors.white,
        shape: StadiumBorder(side: BorderSide(color: dark ? FoodColors.darkLine : FoodColors.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 24, height: 24, child: Center(child: leading)),
              const SizedBox(width: 12),
              Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: dark ? FoodColors.darkText : FoodColors.espresso)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Multicolour "G" mark for Google sign-in.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => const SweepGradient(
        colors: [
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
          Color(0xFF4285F4),
        ],
      ).createShader(rect),
      child: Text(
        'G',
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

/// Shared between sign-in and sign-up.
class MessageBox extends StatelessWidget {
  const MessageBox({super.key, required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? FoodColors.danger : FoodColors.success;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.o(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.o(0.3)),
        ),
        child: Text(text, style: TextStyle(color: color, fontSize: 14, height: 1.4)),
      ),
    );
  }
}

class Spinner extends StatelessWidget {
  const Spinner({super.key, this.color = Colors.white});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final line = dark ? FoodColors.darkLine : FoodColors.line;
    return Row(
      children: [
        Expanded(child: Divider(color: line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or continue with', style: TextStyle(color: dark ? FoodColors.darkMuted : FoodColors.mute, fontSize: 13)),
        ),
        Expanded(child: Divider(color: line)),
      ],
    );
  }
}
