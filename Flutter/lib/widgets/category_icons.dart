import 'package:flutter/material.dart';

/// Picks an icon for a free-form category name coming from the API.
IconData categoryIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('biryani') || n.contains('rice')) return Icons.rice_bowl_outlined;
  if (n.contains('cafe') ||
      n.contains('coffee') ||
      n.contains('tea') ||
      n.contains('beverage')) {
    return Icons.local_cafe_outlined;
  }
  if (n.contains('dessert') ||
      n.contains('sweet') ||
      n.contains('bakery') ||
      n.contains('ice')) {
    return Icons.cake_outlined;
  }
  if (n.contains('pizza')) return Icons.local_pizza_outlined;
  if (n.contains('street') || n.contains('snack') || n.contains('fast')) {
    return Icons.fastfood_outlined;
  }
  if (n.contains('bar') || n.contains('pub')) return Icons.local_bar_outlined;
  return Icons.restaurant_outlined;
}
