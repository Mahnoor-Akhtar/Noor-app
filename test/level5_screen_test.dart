import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/daily_prayer/screens/daily_prayer_screen.dart';
import 'package:noor/features/level5/screens/level5_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/progress/models/prayer_progress.dart';

void main() {
  testWidgets(
      'Tapping Level 5 on NoorLevelMapScreen opens NoorLevel5Screen with 5 prayers, Tahajjud, Darood, Quran, and Sunnat Done buttons',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Scroll so Level 5 is centered in view, then tap Level 5.
    final scrollable = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    scrollable.controller!.jumpTo(scrollable.controller!.offset - 220);
    await tester.pump();

    await tester.tap(find.text('Level 5'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorLevel5Screen), findsOneWidget);
    expect(find.text('Level 5: Taqwa'), findsOneWidget);
    expect(find.text('30 Days'), findsOneWidget);
    expect(find.text('5 Daily Prayers'), findsOneWidget);

    for (final prayer in PrayerName.values) {
      expect(find.byKey(Key('level5_prayer_${prayer.name}')), findsOneWidget);
      expect(find.text(prayer.label), findsOneWidget);
    }

    expect(find.text('Tahajjud'), findsOneWidget);
    expect(find.text('Darood'), findsOneWidget);
    expect(find.text('Morning/Evening\nAzkar and 100 Durood'), findsOneWidget);
    expect(find.text('Quran'), findsOneWidget);
    expect(find.text('Recite 1 page\nof Quran daily'), findsOneWidget);
    expect(find.text('12 Sunnah\nMuakkadah'), findsOneWidget);
    expect(find.text('Done'), findsNWidgets(4));
    expect(find.text('Start'), findsNothing);
    expect(find.text('“Piety is the key to success.”'), findsOneWidget);

    // Tap Done on Tahajjud, Darood, Quran, and Sunnat -> all switch to green completed state.
    for (final id in ['tahajjud', 'darood', 'quran', 'sunnat']) {
      final btn = find.byKey(Key('level5_${id}_done_button'));
      await tester.ensureVisible(btn);
      await tester.tap(btn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(find.byKey(Key('level5_${id}_completed_badge')), findsOneWidget);
      expect(find.byKey(Key('level5_${id}_completed_label')), findsOneWidget);
    }

    // Tapping any of the 5 prayer fields opens Level 1 Daily Task Form.
    final maghribTile = find.byKey(const Key('level5_prayer_maghrib'));
    await tester.ensureVisible(maghribTile);
    await tester.tap(maghribTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorDailyPrayerScreen), findsOneWidget);
    final dailyScreen = tester.widget<NoorDailyPrayerScreen>(
      find.byType(NoorDailyPrayerScreen),
    );
    expect(dailyScreen.level, 1);
    expect(find.text('Daily Prayer'), findsOneWidget);

    // Back returns to Level 5, and back again returns to Level Map.
    await tester.tap(find.byKey(const Key('daily_prayer_back_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevel5Screen), findsOneWidget);

    final backBtn = find.byKey(const Key('level5_back_button'));
    await tester.ensureVisible(backBtn);
    await tester.tap(backBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevelMapScreen), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorLevel5Screen scales cleanly across mobile and tablet sizes',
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
        MaterialApp(home: NoorLevel5Screen(key: ValueKey(size))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
