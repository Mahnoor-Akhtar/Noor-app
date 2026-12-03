import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/daily_prayer/screens/daily_prayer_screen.dart';
import 'package:noor/features/level3/screens/level3_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/progress/models/prayer_progress.dart';

void main() {
  testWidgets(
      'Tapping Level 3 opens NoorLevel3Screen with 5 prayers, Tahajjud, and Quran (no Subah/shaam azkar)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tap Level 3 on the progression map.
    await tester.tap(find.text('Level 3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorLevel3Screen), findsOneWidget);
    expect(find.text('Level 3: Tilawat'), findsOneWidget);
    expect(find.text('30 Days'), findsOneWidget);

    // 5 daily prayer fields present.
    for (final prayer in PrayerName.values) {
      expect(find.byKey(Key('level3_prayer_${prayer.name}')), findsOneWidget);
      expect(find.text(prayer.label), findsOneWidget);
    }

    // Tahajjud and Quran present with Done buttons; Azkar removed.
    expect(find.text('Tahajjud'), findsOneWidget);
    expect(find.text('Quran'), findsOneWidget);
    expect(find.text('Recite 1 page\nof Quran daily'), findsOneWidget);
    expect(find.text('Darood'), findsNothing);
    expect(find.text('Morning/Evening\nAzkar and 100 Durood'), findsNothing);
    expect(find.text('Done'), findsNWidgets(2));
    expect(find.text('Start'), findsNothing);
    expect(find.text('“Recitation brings peace to the soul.”'), findsOneWidget);

    // Tap Tahajjud Done -> switches to Level 2 green completed/tick state.
    final tahajjudBtn = find.byKey(const Key('level3_tahajjud_done_button'));
    await tester.ensureVisible(tahajjudBtn);
    await tester.tap(tahajjudBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.byKey(const Key('level3_tahajjud_completed_badge')), findsOneWidget);
    expect(find.byKey(const Key('level3_tahajjud_completed_label')), findsOneWidget);

    // Tap Quran Done -> switches to green completed/tick state.
    final quranBtn = find.byKey(const Key('level3_quran_done_button'));
    await tester.ensureVisible(quranBtn);
    await tester.tap(quranBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.byKey(const Key('level3_quran_completed_badge')), findsOneWidget);
    expect(find.byKey(const Key('level3_quran_completed_label')), findsOneWidget);

    // Verify tapping any prayer field (e.g., Asr) opens Level 1 Daily Task Form.
    final asrTile = find.byKey(const Key('level3_prayer_asr'));
    await tester.ensureVisible(asrTile);
    await tester.tap(asrTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorDailyPrayerScreen), findsOneWidget);
    final dailyScreen = tester.widget<NoorDailyPrayerScreen>(
      find.byType(NoorDailyPrayerScreen),
    );
    expect(dailyScreen.level, 1);
    expect(find.text('Daily Prayer'), findsOneWidget);

    // Back returns to Level 3, and back again returns to Level Map.
    await tester.tap(find.byKey(const Key('daily_prayer_back_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevel3Screen), findsOneWidget);

    final backBtn = find.byKey(const Key('level3_back_button'));
    await tester.ensureVisible(backBtn);
    await tester.tap(backBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorLevel3Screen scales cleanly across mobile and tablet sizes',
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
        MaterialApp(home: NoorLevel3Screen(key: ValueKey(size))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
