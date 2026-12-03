import 'package:flutter/material.dart';

import '../../level3/screens/level3_screen.dart';

/// Level 4 screen matching the full Level 3 layout (including the
/// Subah/shaam ke azkar & 100 durood task) with identical styling,
/// interactions, and completed states.
class NoorLevel4Screen extends StatelessWidget {
  const NoorLevel4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const NoorLevel3Screen(includeDaroodTask: true);
  }
}
