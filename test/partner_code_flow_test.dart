import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/partner/screens/partner_code_screen.dart';

void main() {
  testWidgets(
      'Tapping Settings icon opens glass menu (not avatar image) and Invite Friend opens Partner Code screen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tapping the top-right profile avatar image must NOT open the dropdown.
    await tester.tap(find.byKey(const Key('hud_profile_avatar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Invite Friend'), findsNothing);

    // Tap the top-left Settings icon to open the glassmorphism dropdown.
    await tester.tap(find.byKey(const Key('hud_settings_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    // Verify glassmorphism menu options appear.
    expect(find.text('Invite Friend'), findsOneWidget);
    expect(find.text('My Progress'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);

    // Tap "Invite Friend" and verify navigation to NoorPartnerCodeScreen.
    await tester.tap(find.text('Invite Friend'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorPartnerCodeScreen), findsOneWidget);
    expect(find.text('Invite Your Partner'), findsOneWidget);
    expect(find.text('482931'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Share Invite Link'), findsOneWidget);
    expect(find.text('Wait for your partner to join'), findsOneWidget);

    // Tap the back button and verify navigation returns to NoorLevelMapScreen.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);
    expect(find.byType(NoorPartnerCodeScreen), findsNothing);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorPartnerCodeScreen Copy and Share actions work cleanly across screen sizes',
      (tester) async {
    String? copiedCode;
    var shared = false;

    const viewSizes = [
      Size(320, 568),
      Size(390, 844),
      Size(430, 932),
      Size(768, 1024),
    ];

    for (final size in viewSizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          home: NoorPartnerCodeScreen(
            onCopyTap: (code) => copiedCode = code,
            onShareTap: () => shared = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }

    // Verify interactive Copy & Share buttons on mobile viewport.
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      MaterialApp(
        home: NoorPartnerCodeScreen(
          onCopyTap: (code) => copiedCode = code,
          onShareTap: () => shared = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));

    await tester.tap(find.text('Copy'));
    await tester.pump();
    expect(copiedCode, '482931');
    expect(find.text('Copied'), findsOneWidget);

    await tester.tap(find.text('Share Invite Link'));
    await tester.pump();
    expect(shared, isTrue);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
