import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/daily_prayer/screens/daily_prayer_screen.dart';
import 'package:noor/features/level2/screens/level2_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/progress/models/prayer_progress.dart';

void main() {
  testWidgets(
      'Tapping Level 2 on NoorLevelMapScreen opens NoorLevel2Screen, Current Tasks opens Level 1 form, and Done completes Tahajjud',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tap Level 2 on the progression map.
    await tester.tap(find.text('Level 2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorLevel2Screen), findsOneWidget);
    expect(find.text('Level 2: Istiqamat'), findsOneWidget);
    expect(find.text('21 Days'), findsOneWidget);
    expect(find.text('Current Tasks'), findsOneWidget);
    for (final prayer in PrayerName.values) {
      expect(find.text(prayer.label), findsOneWidget);
    }
    expect(find.text('New Task'), findsOneWidget);
    expect(find.text('Tahajjud'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    expect(find.byKey(const Key('tahajjud_completed_badge')), findsNothing);
    expect(find.byKey(const Key('tahajjud_completed_label')), findsNothing);

    // Tap Done -> switches to pressed/completed state and shows completion visuals.
    await tester.tap(find.byKey(const Key('tahajjud_done_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));

    expect(find.byKey(const Key('tahajjud_completed_badge')), findsOneWidget);
    expect(find.byKey(const Key('tahajjud_completed_label')), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    // Tap "Current Tasks" -> opens Level 1 Daily Task Form exactly as it exists.
    await tester.tap(find.text('Current Tasks'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorDailyPrayerScreen), findsOneWidget);
    final dailyScreen = tester.widget<NoorDailyPrayerScreen>(
      find.byType(NoorDailyPrayerScreen),
    );
    expect(dailyScreen.level, 1);
    expect(find.text('Daily Prayer'), findsOneWidget);
    expect(find.text('TRACK YOUR PRAYERS'), findsOneWidget);

    // Navigate back to Level 2 screen.
    await tester.tap(find.byKey(const Key('daily_prayer_back_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevel2Screen), findsOneWidget);

    // Navigate back to Level Map screen.
    await tester.tap(find.byKey(const Key('level2_back_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorLevel2Screen scales cleanly across mobile and tablet sizes',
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
        MaterialApp(home: NoorLevel2Screen(key: ValueKey(size))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
