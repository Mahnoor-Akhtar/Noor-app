import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/calendar/screens/calendar_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';

void main() {
  testWidgets(
      'Profile dropdown Calendar option opens NoorCalendarScreen and back returns',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const Key('hud_settings_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(find.text('Calendar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorCalendarScreen), findsOneWidget);
    expect(find.text('My Progress'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('My Calendar'), findsOneWidget);
    expect(find.text("Partner's Calendar"), findsOneWidget);
    expect(find.text('Your Day Summary'), findsOneWidget);
    expect(find.text('5 Prayers Completed'), findsOneWidget);
    expect(find.text('— Al-Baqarah 2:153'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('Challenges'), findsNothing);
    expect(find.text('Rewards'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'NoorCalendarScreen supports day selection, month navigation, and Partner toggle',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorCalendarScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    // Select day 3 (Late in Dec 2026) and verify Day Summary updates.
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(find.text('4 On Time, 1 Late'), findsOneWidget);
    expect(find.text('Keep Going!'), findsOneWidget);

    // Switch to Partner's Calendar.
    await tester.tap(find.text("Partner's Calendar"));
    await tester.pump();
    expect(find.text("Partner's Day Summary"), findsOneWidget);

    // Navigate to next month (January 2027) and back to December 2026.
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pump();
    expect(find.text('January 2027'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pump();
    expect(find.text('December 2026'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorCalendarScreen scales cleanly across mobile and tablet viewports',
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

      await tester.pumpWidget(const MaterialApp(home: NoorCalendarScreen()));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
