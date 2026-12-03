import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'features/auth/screens/sign_in_screen.dart';
import 'features/levels/screens/level_map_screen.dart';
import 'features/splash/noor_splash_screen.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const NoorApp());
}

/// Root widget for the Noor mobile application.
class NoorApp extends StatelessWidget {
  const NoorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Noor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09001A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF870ED5),
          brightness: Brightness.dark,
        ),
      ),
      home: Builder(
        builder: (context) {
          return NoorSplashScreen(
            onCompleted: () async {
              final isLoggedIn = await AuthService().isLoggedIn();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                PageRouteBuilder<void>(
                  transitionDuration: const Duration(milliseconds: 500),
                  pageBuilder: (_, _, _) => isLoggedIn
                      ? const NoorLevelMapScreen()
                      : const NoorSignInScreen(),
                  transitionsBuilder: (_, animation, _, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
