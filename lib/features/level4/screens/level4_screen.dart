import 'package:flutter/material.dart';

import '../../level2/painters/level2_card_painters.dart';
import '../../level3/screens/level3_screen.dart';

/// Level 4: Zikr screen using the yellow/gold theme and cumulative tasks
/// (5 prayers, Tahajjud, Quran, and Morning/Evening Azkar & 100 Durood).
class NoorLevel4Screen extends StatelessWidget {
  const NoorLevel4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const NoorLevel3Screen(
      includeDaroodTask: true,
      headerTitle: 'Level 4: Zikr',
      cardTheme: LevelCardTheme.gold,
      quote: '“Zikr se dil ko sukoon milta hai.”',
    );
  }
}
