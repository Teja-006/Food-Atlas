import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/config/app_images.dart';
import '../core/theme/app_theme.dart';
import 'restaurant_image.dart' show optimizedImageUrl;

/// Charminar for the first onboarding screen.
///
/// If `assets/images/charminar.png` exists it is shown (cropped to fill);
/// otherwise a hand-drawn warm illustration is painted instead.
class CharminarArt extends StatelessWidget {
  const CharminarArt({super.key, this.assetPath = 'assets/images/charminar.png'});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      optimizedImageUrl(AppImages.charminar, width: 900),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.topCenter,
      errorBuilder: (context, error, stack) => const FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 300,
          height: 360,
          child: CustomPaint(painter: _CharminarPainter()),
        ),
      ),
    );
  }
}

class _CharminarPainter extends CustomPainter {
  const _CharminarPainter();

  static const _stone = Color(0xFFEBD3A8);
  static const _shade = Color(0xFFCDA372);
  static const _deep = Color(0xFF9B6E3E);
  static const _dark = Color(0xFF6B4524);

  Paint _fill(Color c) => Paint()..color = c;

  Path _arch(Rect r) {
    final p = Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, r.top + r.width / 2)
      ..arcToPoint(
        Offset(r.right, r.top + r.width / 2),
        radius: Radius.circular(r.width / 2),
        clockwise: true,
      )
      ..lineTo(r.right, r.bottom)
      ..close();
    return p;
  }

  Path _pointedArch(Rect r) {
    final cx = r.center.dx;
    final spring = r.top + r.height * 0.4;
    return Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, spring)
      ..quadraticBezierTo(r.left, r.top + r.height * 0.1, cx, r.top)
      ..quadraticBezierTo(r.right, r.top + r.height * 0.1, r.right, spring)
      ..lineTo(r.right, r.bottom)
      ..close();
  }

  void _minaret(Canvas canvas, double cx, double baseY, double topY, double w) {
    // Shaft
    final shaft = Path()
      ..moveTo(cx - w / 2, baseY)
      ..lineTo(cx - w * 0.34, topY)
      ..lineTo(cx + w * 0.34, topY)
      ..lineTo(cx + w / 2, baseY)
      ..close();
    canvas.drawPath(shaft, _fill(_stone));
    // Shaded right half
    final shadePath = Path()
      ..moveTo(cx + w * 0.08, baseY)
      ..lineTo(cx + w * 0.06, topY)
      ..lineTo(cx + w * 0.34, topY)
      ..lineTo(cx + w / 2, baseY)
      ..close();
    canvas.drawPath(shadePath, _fill(_shade.o(0.7)));

    // Balcony rings with small arches
    final height = baseY - topY;
    for (final f in [0.34, 0.6, 0.82]) {
      final y = baseY - height * f;
      final ringW = w * (1.55 - f * 0.25);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, y), width: ringW, height: 7),
          const Radius.circular(3),
        ),
        _fill(_deep),
      );
      canvas.drawPath(
        _arch(Rect.fromCenter(center: Offset(cx, y - 11), width: w * 0.34, height: 14)),
        _fill(_dark.o(0.55)),
      );
    }

    // Dome, neck and finial
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, topY - 3), width: w * 0.72, height: 8),
      _fill(_deep),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, topY - 17), width: w * 0.96, height: 28),
      _fill(_stone),
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, topY - 17), width: w * 0.96, height: 28),
      -math.pi / 2,
      math.pi,
      true,
      _fill(_shade.o(0.7)),
    );
    canvas.drawLine(
      Offset(cx, topY - 30),
      Offset(cx, topY - 44),
      Paint()
        ..color = _deep
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(cx, topY - 46), 3.4, _fill(_deep));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.scale(w / 300, h / 360);

    // Back minarets (lighter, behind the body)
    _minaret(canvas, 108, 200, 86, 15);
    _minaret(canvas, 192, 200, 86, 15);

    // Main body
    const body = Rect.fromLTRB(82, 150, 218, 360);
    canvas.drawRect(body, _fill(_stone));
    canvas.drawRect(const Rect.fromLTRB(185, 150, 218, 360), _fill(_shade.o(0.45)));

    // Parapet with small domes
    canvas.drawRect(const Rect.fromLTRB(76, 138, 224, 152), _fill(_deep));
    for (var i = 0; i < 9; i++) {
      final x = 88.0 + i * 16.5;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, 138), width: 13, height: 18),
        math.pi,
        math.pi,
        true,
        _fill(_stone),
      );
    }

    // Upper arcade
    for (var i = 0; i < 5; i++) {
      final x = 94.0 + i * 25.5;
      canvas.drawPath(_arch(Rect.fromLTWH(x, 164, 17, 34)), _fill(_dark.o(0.6)));
    }
    canvas.drawRect(const Rect.fromLTRB(82, 206, 218, 216), _fill(_deep.o(0.85)));

    // Middle arcade
    for (var i = 0; i < 4; i++) {
      final x = 96.0 + i * 31;
      canvas.drawPath(_arch(Rect.fromLTWH(x, 226, 20, 44)), _fill(_dark.o(0.5)));
    }
    canvas.drawRect(const Rect.fromLTRB(82, 282, 218, 290), _fill(_deep.o(0.7)));

    // Grand central arch
    canvas.drawPath(_pointedArch(const Rect.fromLTRB(122, 262, 178, 360)), _fill(_dark));
    canvas.drawPath(
      _pointedArch(const Rect.fromLTRB(130, 276, 170, 360)),
      _fill(const Color(0xFFF6E3BD).o(0.55)),
    );

    // Front minarets (larger, on top of the body)
    _minaret(canvas, 70, 360, 70, 26);
    _minaret(canvas, 230, 360, 70, 26);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Simple sketched city map with a dotted route, used on onboarding screen 3.
class MapSketch extends StatelessWidget {
  const MapSketch({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(painter: _MapSketchPainter());
  }
}

class _MapSketchPainter extends CustomPainter {
  const _MapSketchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final road = Paint()
      ..color = Colors.white.o(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final minor = Paint()
      ..color = Colors.white.o(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawLine(Offset(0, h * 0.3), Offset(w, h * 0.55), road);
    canvas.drawLine(Offset(w * 0.2, 0), Offset(w * 0.45, h), road);
    canvas.drawLine(Offset(w * 0.75, 0), Offset(w * 0.6, h), road);
    for (var i = 1; i < 6; i++) {
      canvas.drawLine(Offset(0, h * i / 6), Offset(w, h * i / 6 + 18), minor);
    }
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.52),
      h * 0.2,
      Paint()..color = FoodColors.beige.o(0.55),
    );

    // Dotted route
    final route = Path()
      ..moveTo(w * 0.14, h * 0.8)
      ..cubicTo(w * 0.35, h * 0.55, w * 0.3, h * 0.8, w * 0.52, h * 0.55)
      ..cubicTo(w * 0.7, h * 0.35, w * 0.6, h * 0.3, w * 0.78, h * 0.18);
    final dash = Paint()
      ..color = FoodColors.brown
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (final metric in route.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), dash);
        d += 11;
      }
    }

    // Start marker
    canvas.drawCircle(Offset(w * 0.14, h * 0.8), 9, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.14, h * 0.8), 5.5, Paint()..color = FoodColors.brown);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
