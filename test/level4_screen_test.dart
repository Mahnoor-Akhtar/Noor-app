import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/daily_prayer/screens/daily_prayer_screen.dart';
import 'package:noor/features/level4/screens/level4_screen.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/progress/models/prayer_progress.dart';

void main() {
  testWidgets(
      'Tapping Level 4 opens NoorLevel4Screen matching Level 3 layout with Tahajjud, Quran, and Darood Done buttons',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: NoorLevelMapScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tap Level 4 on the progression map.
    await tester.tap(find.text('Level 4'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorLevel4Screen), findsOneWidget);
    expect(find.text('Level 3: Tilawat'), findsOneWidget);
    expect(find.text('30 Days'), findsOneWidget);

    for (final prayer in PrayerName.values) {
      expect(find.byKey(Key('level3_prayer_${prayer.name}')), findsOneWidget);
      expect(find.text(prayer.label), findsOneWidget);
    }

    expect(find.text('Tahajjud'), findsOneWidget);
    expect(find.text('Quran'), findsOneWidget);
    expect(find.text('Recite 1 page\nof Quran daily'), findsOneWidget);
    expect(find.text('Darood'), findsOneWidget);
    expect(find.text('Morning/Evening\nAzkar and 100 Durood'), findsOneWidget);
    expect(find.text('Done'), findsNWidgets(3));

    for (final id in ['tahajjud', 'quran', 'darood']) {
      final btn = find.byKey(Key('level3_${id}_done_button'));
      await tester.ensureVisible(btn);
      await tester.tap(btn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(find.byKey(Key('level3_${id}_completed_badge')), findsOneWidget);
      expect(find.byKey(Key('level3_${id}_completed_label')), findsOneWidget);
    }

    // Tapping a prayer field opens Level 1 Daily Task Form.
    final fajrTile = find.byKey(const Key('level3_prayer_fajr'));
    await tester.ensureVisible(fajrTile);
    await tester.tap(fajrTile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NoorDailyPrayerScreen), findsOneWidget);
    final dailyScreen = tester.widget<NoorDailyPrayerScreen>(
      find.byType(NoorDailyPrayerScreen),
    );
    expect(dailyScreen.level, 1);

    await tester.tap(find.byKey(const Key('daily_prayer_back_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(NoorLevel4Screen), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorLevel4Screen scales cleanly across mobile and tablet sizes',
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
        MaterialApp(home: NoorLevel4Screen(key: ValueKey(size))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
