import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/auth/models/auth_form_data.dart';
import 'package:noor/features/auth/screens/sign_in_screen.dart';
import 'package:noor/features/auth/screens/sign_up_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';

void main() {
  testWidgets('NoorSignUpScreen renders all fields, button, and footer link',
      (tester) async {
    SignUpFormData? submitted;
    var loginTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: NoorSignUpScreen(
          onSubmit: (data) => submitted = data,
          onLoginTap: () => loginTapped = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text("Enter Partner's Invite Code"), findsOneWidget);
    expect(find.text('Already have an account?'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Amina Khan');
    await tester.enterText(find.byType(TextField).at(1), 'amina@noor.app');
    await tester.enterText(find.byType(TextField).at(2), 'secret123');
    await tester.enterText(find.byType(TextField).at(3), 'secret123');
    await tester.enterText(find.byType(TextField).at(4), 'NOOR-786');

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(submitted, isNotNull);
    expect(submitted!.fullName, 'Amina Khan');
    expect(submitted!.email, 'amina@noor.app');
    expect(submitted!.partnerInviteCode, 'NOOR-786');

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(loginTapped, isTrue);
  });

  testWidgets('NoorSignInScreen renders fields, password toggle, and Sign Up link',
      (tester) async {
    SignInFormData? submitted;
    var signUpTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: NoorSignInScreen(
          onSubmit: (data) => submitted = data,
          onSignUpTap: () => signUpTapped = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login to continue your journey'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    // Toggle password visibility icon.
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'amina@noor.app');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(submitted?.email, 'amina@noor.app');
    expect(submitted?.password, 'secret123');

    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    expect(signUpTapped, isTrue);
  });

  testWidgets('Auth screens scale cleanly across mobile and tablet viewports',
      (tester) async {
    const viewSizes = [
      Size(320, 568),
      Size(390, 844),
      Size(430, 932),
      Size(768, 1024),
    ];

    for (final size in viewSizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(const MaterialApp(home: NoorSignUpScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const MaterialApp(home: NoorSignInScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Login button navigates to NoorLevelMapScreen without credentials',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorSignInScreen()));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(NoorLevelMapScreen), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
