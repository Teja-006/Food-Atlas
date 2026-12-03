import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_services.dart';
import '../core/routes.dart';
import '../core/theme/app_theme.dart';
import '../data/models/restaurant.dart';
import 'notice_panel.dart';

/// Saves or un-saves [restaurant] through the existing saved-places API.
/// Sends signed-out visitors to the sign-in screen.
Future<void> toggleSaved(BuildContext context, Restaurant restaurant) async {
  if (FirebaseAuth.instance.currentUser == null) {
    Navigator.of(context).pushNamed(AppRoutes.signIn);
    return;
  }
  final wasSaved = savedPlacesStore.contains(restaurant.id);
  try {
    await savedPlacesStore.toggle(restaurant);
    if (context.mounted) {
      showFoodSnack(context, wasSaved ? 'Removed from saved' : 'Saved to your places');
    }
  } catch (_) {
    if (context.mounted) showFoodSnack(context, 'Could not update saved places.');
  }
}

/// Bookmark icon that reflects the shared saved-places state.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.restaurant, this.size = 22});

  final Restaurant restaurant;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: savedPlacesStore,
      builder: (context, _) {
        final saved = savedPlacesStore.contains(restaurant.id);
        return IconButton(
          tooltip: saved ? 'Remove from saved' : 'Save place',
          visualDensity: VisualDensity.compact,
          onPressed: () => toggleSaved(context, restaurant),
          icon: Icon(
            saved ? Icons.bookmark : Icons.bookmark_border,
            size: size,
            color: saved ? FoodColors.brown : FoodColors.espresso.o(0.7),
          ),
        );
      },
    );
  }
}
