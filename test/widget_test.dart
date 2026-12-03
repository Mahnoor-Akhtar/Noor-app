import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/auth/screens/sign_in_screen.dart';
import 'package:noor/features/auth/screens/sign_up_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/splash/noor_splash_screen.dart';
import 'package:noor/main.dart';
import 'package:noor/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets('NoorApp renders NoorSplashScreen without extra UI', (tester) async {
    await tester.pumpWidget(const NoorApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(NoorSplashScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NoorSplashScreen),
        matching: find.byType(CustomPaint),
      ),
      findsNWidgets(5),
    );
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('NoorSplashScreen scales cleanly across mobile and tablet sizes',
      (tester) async {
    const viewSizes = [
      Size(320, 568), // Compact phone
      Size(390, 844), // Standard modern phone
      Size(430, 932), // Large phone
      Size(768, 1024), // Tablet
    ];

    for (final size in viewSizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(NoorApp(key: ValueKey(size)));
      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(NoorSplashScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'NoorSplashScreen completes 3-second animation and navigates to auth',
      (tester) async {
    await tester.pumpWidget(const NoorApp());

    // Sample smooth 60 FPS ticks during the 3-second splash duration.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    }

    // Complete the 3-second splash + async SharedPreferences check + 500ms fade.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(NoorSignInScreen), findsOneWidget);

    // Verify Sign In -> Sign Up navigation works cleanly.
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(NoorSignUpScreen), findsOneWidget);

    // Verify Sign Up -> Sign In navigation works cleanly.
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(NoorSignInScreen), findsOneWidget);
  });

  testWidgets(
      'NoorSplashScreen skips SignIn and navigates to LevelMap when isLoggedIn is true',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AuthService.isLoggedInKey: true,
    });

    await tester.pumpWidget(const NoorApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(NoorLevelMapScreen), findsOneWidget);
    expect(find.byType(NoorSignInScreen), findsNothing);
  });
}
