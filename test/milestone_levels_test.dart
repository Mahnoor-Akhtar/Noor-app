import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/daily_prayer/screens/daily_prayer_screen.dart';
import 'package:noor/features/levels/models/level_data.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/levels/screens/milestone_level_screen.dart';
import 'package:noor/features/progress/models/prayer_progress.dart';

void main() {
  testWidgets(
      'Tapping Level 6 and Level 10 chest on NoorLevelMapScreen opens NoorMilestoneLevelScreen with cumulative tasks and Done -> completed states',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Scroll up to bring Level 6 into view and tap it.
    final scrollable = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    scrollable.controller!.jumpTo(scrollable.controller!.offset - 360);
    await tester.pump();

    await tester.tap(find.text('Level 6'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorMilestoneLevelScreen), findsOneWidget);
    expect(find.text('Level 6: Sabr (Patience)'), findsOneWidget);
    expect(find.text('30 Days'), findsOneWidget);
    expect(find.text('5 Daily Prayers'), findsOneWidget);
    expect(find.text('Tahajjud'), findsOneWidget);
    expect(find.text('Surah Mulk and bedtime\nAzkar before sleeping'), findsOneWidget);

    for (final id in ['tahajjud', 'darood', 'quran', 'sunnat', 'bedtime']) {
      final btn = find.byKey(Key('level6_${id}_done_button'));
      await tester.ensureVisible(btn);
      await tester.tap(btn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 240));
      expect(find.byKey(Key('level6_${id}_completed_badge')), findsOneWidget);
      expect(find.byKey(Key('level6_${id}_completed_label')), findsOneWidget);
    }

    // Tapping a prayer field opens Level 1 Daily Task Form.
    final fajrTile = find.byKey(const Key('level6_prayer_fajr'));
    await tester.ensureVisible(fajrTile);
    await tester.tap(fajrTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorDailyPrayerScreen), findsOneWidget);
    expect(
      tester.widget<NoorDailyPrayerScreen>(find.byType(NoorDailyPrayerScreen)).level,
      1,
    );

    await tester.tap(find.byKey(const Key('daily_prayer_back_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    final backBtn = find.byKey(const Key('level6_back_button'));
    await tester.ensureVisible(backBtn);
    await tester.tap(backBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);

    // Tapping the Level 10 treasure chest at top horizon opens Level 10 screen.
    await tester.tapAt(const Offset(195, 145));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorMilestoneLevelScreen), findsOneWidget);
    expect(find.text('Level 10: Ihsan (Excellence)'), findsOneWidget);
    expect(find.text('45 Days'), findsOneWidget);
    expect(find.text('6 Rakat Awwabin\nafter Maghrib'), findsOneWidget);
    expect(find.text('Recite 5 pages\nof Quran daily'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Levels 6-10 render all metadata and scale cleanly on all viewports',
      (tester) async {
    const viewSizes = [
      Size(320, 568),
      Size(390, 844),
      Size(768, 1024),
    ];

    for (var lv = 6; lv <= 10; lv++) {
      final def = levelDefinitionFor(lv);
      for (final size in viewSizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            home: NoorMilestoneLevelScreen(
              key: ValueKey('lv_${lv}_$size'),
              level: lv,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 180));
        expect(find.text('Level $lv: ${def.name}'), findsOneWidget);
        expect(find.text('${def.days} Days'), findsOneWidget);
        for (final prayer in PrayerName.values) {
          expect(find.byKey(Key('level${lv}_prayer_${prayer.name}')), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
