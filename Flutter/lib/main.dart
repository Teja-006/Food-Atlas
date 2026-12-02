import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/layout/phone_frame.dart';
import 'core/routes.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FoodAtlasApp());
}

class FoodAtlasApp extends StatelessWidget {
  const FoodAtlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Atlas',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      onGenerateRoute: AppRoutes.generate,
      // Every route is shown inside the responsive phone frame.
      builder: (context, child) => PhoneFrame(child: child ?? const SizedBox.shrink()),
    );
  }
}
