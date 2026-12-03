import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/levels/screens/level_map_screen.dart';
import 'package:noor/features/levels/widgets/level_node_widget.dart';

void main() {
  testWidgets(
      'NoorLevelMapScreen keeps Level 10 chest visible at top while starting at bottom Level 1',
      (tester) async {
    int? tappedLevel;
    var chestTapped = false;
    var profileTapped = false;
    var pointsTapped = false;
    var settingsTapped = false;

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        home: NoorLevelMapScreen(
          onLevelTap: (level) => tappedLevel = level,
          onChestTap: () => chestTapped = true,
          onProfileTap: () => profileTapped = true,
          onPointsTap: () => pointsTapped = true,
          onSettingsTap: () => settingsTapped = true,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // HUD: top-left Settings icon, right 125 points + circular avatar (no Rafiq pill),
    // active Level 1, 8 locked nodes (Levels 2-9), and no visible scrollbar.
    expect(find.text('Rafiq'), findsNothing);
    expect(find.byKey(const Key('hud_settings_button')), findsOneWidget);
    expect(find.byKey(const Key('hud_profile_avatar')), findsOneWidget);
    expect(find.text('125'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.byIcon(Icons.lock), findsNWidgets(8));
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.byType(Scrollbar), findsNothing);

    // Settings button sits on the top-left; profile avatar sits on the top-right.
    final settingsPos =
        tester.getTopLeft(find.byKey(const Key('hud_settings_button')));
    final avatarPos =
        tester.getTopLeft(find.byKey(const Key('hud_profile_avatar')));
    expect(settingsPos.dx, lessThan(40));
    expect(avatarPos.dx, greaterThan(320));

    for (var lvl = 1; lvl <= 9; lvl++) {
      expect(find.text('Level $lvl'), findsOneWidget);
    }
    expect(find.text('Level 10'), findsNothing);

    // All 4 starting levels (Level 1..Level 4) fit completely inside the
    // visible viewport below the Level 10 horizon.
    final level1TopLeft = tester.getTopLeft(find.text('Level 1'));
    final level4OrbTop = tester.getTopLeft(find.byType(LevelNodeWidget).at(3));
    expect(level1TopLeft.dy, greaterThan(450));
    expect(level1TopLeft.dy, lessThan(844));
    expect(level4OrbTop.dy, greaterThan(235));
    expect(level4OrbTop.dy, lessThan(400));

    await tester.tap(find.text('Level 1'));
    await tester.pump();
    expect(tappedLevel, 1);

    // Tapping the treasure chest at top horizon still triggers Level 10/chest.
    await tester.tapAt(const Offset(195, 145));
    await tester.pump();
    expect(tappedLevel, 10);
    expect(chestTapped, isTrue);

    await tester.tap(find.byKey(const Key('hud_profile_avatar')));
    await tester.pump();
    expect(profileTapped, isTrue);

    await tester.tap(find.text('125'));
    await tester.pump();
    expect(pointsTapped, isTrue);

    await tester.tap(find.byKey(const Key('hud_settings_button')));
    await tester.pump();
    expect(settingsTapped, isTrue);

    // Scroll all the way upward to discover Level 9 right below Level 10.
    final scrollable = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    scrollable.controller!.jumpTo(0.0);
    await tester.pump();
    final level9Pos = tester.getTopLeft(find.text('Level 9'));
    expect(level9Pos.dy, greaterThan(220));
    expect(level9Pos.dy, lessThan(500));

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('NoorLevelMapScreen scales and scrolls cleanly on all screen sizes',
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
        MaterialApp(home: NoorLevelMapScreen(key: ValueKey(size))),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
