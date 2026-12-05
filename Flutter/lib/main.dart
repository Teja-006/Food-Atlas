import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'core/layout/phone_frame.dart';
import 'core/app_services.dart';
import 'core/app_settings.dart';
import 'core/routes.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kIsWeb) {
    // Keep the user signed in across page reloads and browser restarts.
    try {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    } catch (_) {}
  }
  await AppSettings.init();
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
      builder: (context, child) => ListenableBuilder(
        listenable: appSettings,
        builder: (context, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(appSettings.textScale),
          ),
          child: PhoneFrame(
  child: child ?? const SizedBox.shrink(),
),
        ),
      ),
    );
  }
}
