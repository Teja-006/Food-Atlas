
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

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kIsWeb) {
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
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Food Atlas',
          debugShowCheckedModeBanner: false,

          theme: buildAppTheme(),
          darkTheme: buildDarkAppTheme(),

          // Follow device appearance unless the user chooses manually.
          themeMode: appSettings.materialThemeMode,

          onGenerateRoute: AppRoutes.generate,

          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(appSettings.textScale),
              ),
              child: PhoneFrame(
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
        );
      },
    );
  }
}
