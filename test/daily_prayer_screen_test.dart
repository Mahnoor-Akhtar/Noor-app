import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/daily_prayer/screens/daily_prayer_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/progress/models/prayer_progress.dart';

void main() {
  testWidgets(
      'Tapping any level on NoorLevelMapScreen opens NoorDailyPrayerScreen with that level',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tap active Level 1.
    await tester.tap(find.text('Level 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorDailyPrayerScreen), findsOneWidget);
    final lvl1Screen = tester.widget<NoorDailyPrayerScreen>(
      find.byType(NoorDailyPrayerScreen),
    );
    expect(lvl1Screen.level, 1);
    expect(find.text('Daily Prayer'), findsOneWidget);
    expect(find.text('TRACK YOUR PRAYERS'), findsOneWidget);
    expect(find.text('Safar / Bimari Mode'), findsOneWidget);
    for (final prayer in PrayerName.values) {
      expect(find.text(prayer.label), findsOneWidget);
    }
    expect(find.text('On Time'), findsNWidgets(5));
    expect(find.text('Late'), findsNWidgets(5));
    expect(find.text('Missed'), findsNWidgets(5));
    expect(find.text('Pending Qaza:'), findsOneWidget);
    expect(find.text('2/10'), findsOneWidget);

    // Go back to NoorLevelMapScreen.
    await tester.tap(find.byKey(const Key('daily_prayer_back_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);
    expect(find.byType(NoorDailyPrayerScreen), findsNothing);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'NoorDailyPrayerScreen updates prayer statuses, Safar mode, and Pending Qaza dynamically',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    bool? safarVal;
    PrayerName? changedPrayer;
    PrayerStatus? changedStatus;

    await tester.pumpWidget(
      MaterialApp(
        home: NoorDailyPrayerScreen(
          level: 4,
          onSafarModeChanged: (v) => safarVal = v,
          onPrayerStatusChanged: (p, s) {
            changedPrayer = p;
            changedStatus = s;
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Toggle Safar / Bimari Mode switch.
    await tester.tap(find.byKey(const Key('safar_bimari_switch')));
    await tester.pump();
    expect(safarVal, isFalse);

    // Mark Zuhr as Missed -> Pending Qaza increases from 2/10 to 3/10.
    await tester.tap(find.byKey(const Key('prayer_zuhr_missed')));
    await tester.pump();
    expect(changedPrayer, PrayerName.zuhr);
    expect(changedStatus, PrayerStatus.missed);
    expect(find.text('3/10'), findsOneWidget);

    // Change Isha to On Time -> Pending Qaza decreases to 2/10.
    await tester.tap(find.byKey(const Key('prayer_isha_onTime')));
    await tester.pump();
    expect(changedPrayer, PrayerName.isha);
    expect(changedStatus, PrayerStatus.onTime);
    expect(find.text('2/10'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'NoorDailyPrayerScreen scales cleanly across mobile and tablet viewports',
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

      await tester.pumpWidget(
        const MaterialApp(home: NoorDailyPrayerScreen(level: 2)),
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
