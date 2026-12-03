import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/calendar/screens/calendar_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/progress/models/prayer_progress.dart';
import 'package:noor/features/progress/screens/progress_screen.dart';

void main() {
  testWidgets(
      'Tapping My Progress in profile dropdown opens NoorProgressScreen and Calendar opens NoorCalendarScreen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const Key('hud_settings_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    await tester.tap(find.text('My Progress'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorProgressScreen), findsOneWidget);
    expect(find.text("Today's Progress"), findsOneWidget);
    expect(find.text('My Progress'), findsOneWidget);
    expect(find.text("Partner's Progress"), findsOneWidget);

    for (final prayer in PrayerName.values) {
      expect(find.text(prayer.label), findsNWidgets(2));
    }
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(9));
    expect(find.byIcon(Icons.access_time_filled_rounded), findsOneWidget);
    expect(find.text("— Al-Ma'idah: 2"), findsOneWidget);

    // Tapping top-right calendar icon opens NoorCalendarScreen.
    await tester.tap(find.byIcon(Icons.event_available_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorCalendarScreen), findsOneWidget);

    // Back button returns to NoorProgressScreen, and again to NoorLevelMapScreen.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorProgressScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);
    expect(find.byType(NoorProgressScreen), findsNothing);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Tapping a prayer in My Progress updates status live',
      (tester) async {
    PrayerName? changedPrayer;
    PrayerStatus? changedStatus;

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        home: NoorProgressScreen(
          onMyPrayerChanged: (prayer, status) {
            changedPrayer = prayer;
            changedStatus = status;
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));

    // Tap "Fajr" inside the top "My Progress" card.
    await tester.tap(find.text('Fajr').first);
    await tester.pump();

    expect(changedPrayer, PrayerName.fajr);
    expect(changedStatus, PrayerStatus.late);
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(8));
    expect(find.byIcon(Icons.access_time_filled_rounded), findsNWidgets(2));

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorProgressScreen scales cleanly across mobile and tablet viewports',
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

      await tester.pumpWidget(const MaterialApp(home: NoorProgressScreen()));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
