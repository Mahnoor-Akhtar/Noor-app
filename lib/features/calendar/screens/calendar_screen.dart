import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/auth_service.dart';
import '../../../services/prayer_sync_service.dart';
import '../../auth/widgets/cosmic_glass_card.dart';
import '../../partner/painters/handshake_emblem_painter.dart';
import '../../progress/painters/prayer_icons_painter.dart';
import '../models/calendar_day_record.dart';
import '../painters/calendar_backdrop_painter.dart';

/// Dedicated Calendar screen faithfully recreating `Chlender.png`:
/// cosmic night sky, crescent moon, illuminated mosque, segmented
/// My/Partner's Calendar switch, interactive glowing month grid, Day Summary
/// arch card, Quranic quote card with palm silhouettes, and bottom nav bar.
class NoorCalendarScreen extends StatefulWidget {
  const NoorCalendarScreen({
    super.key,
    this.initialDate,
    this.onBackTap,
  });

  final DateTime? initialDate;
  final VoidCallback? onBackTap;

  @override
  State<NoorCalendarScreen> createState() => _NoorCalendarScreenState();
}

class _NoorCalendarScreenState extends State<NoorCalendarScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final CalendarBackdropPainter _backdropPainter;
  final AuthService _authService = AuthService();
  final PrayerSyncService _syncService = PrayerSyncService();

  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  bool _isPartner = false;

  Map<String, Map<String, dynamic>> _myLogs = const {};
  Map<String, Map<String, dynamic>> _partnerLogs = const {};
  int _myCurrentLevel = 1;
  int _partnerCurrentLevel = 1;
  StreamSubscription<Map<String, Map<String, dynamic>>>? _myLogsSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  StreamSubscription<Map<String, Map<String, dynamic>>>? _partnerLogsSub;
  String? _activePartnerUid;

  bool get _useFirestore =>
      Firebase.apps.isNotEmpty && _authService.currentUser != null;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _shortMonthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  void initState() {
    super.initState();
    final initial =
        widget.initialDate ??
        (_useFirestore ? DateTime.now() : DateTime(2026, 12, 16));
    _selectedDate = initial;
    _focusedMonth = DateTime(initial.year, initial.month, 1);

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _backdropPainter = CalendarBackdropPainter(
      ambientAnimation: _ambientController,
    );
    _startFirestoreLogs();
  }

  void _startFirestoreLogs() {
    if (!_useFirestore) return;
    final uid = _authService.currentUser!.uid;

    _myLogsSub = _syncService.watchUserLogsByDate(uid).listen((logs) {
      if (!mounted) return;
      setState(() => _myLogs = logs);
    }, onError: (_, _) {});

    _userSub = _authService.watchMyUserDoc()?.listen((userSnap) async {
      final userData = userSnap.data();
      final myLvl = userData?['currentLevel'];
      if (mounted && myLvl is int) {
        setState(() => _myCurrentLevel = myLvl.clamp(1, 20));
      }

      final partnerUid = userData?['partnerUid'] as String?;
      if (partnerUid == null || partnerUid.isEmpty) {
        await _partnerLogsSub?.cancel();
        _partnerLogsSub = null;
        _activePartnerUid = null;
        if (!mounted) return;
        setState(() => _partnerLogs = const {});
        return;
      }

      if (_activePartnerUid == partnerUid) return;
      _activePartnerUid = partnerUid;

      final partnerProfile = await _authService.getUserProfile(partnerUid);
      final partnerLvl = partnerProfile?['currentLevel'];
      if (mounted && partnerLvl is int) {
        setState(() => _partnerCurrentLevel = partnerLvl.clamp(1, 20));
      }

      await _partnerLogsSub?.cancel();
      _partnerLogsSub = _syncService
          .watchUserLogsByDate(partnerUid)
          .listen((logs) {
        if (!mounted) return;
        setState(() => _partnerLogs = logs);
      }, onError: (_, _) {});
    }, onError: (_, _) {});
  }

  CalendarDayStatus _statusForDate(DateTime date) {
    if (!_useFirestore) {
      return CalendarProgressRepository.statusFor(
        date: date,
        isPartner: _isPartner,
      );
    }
    final key = PrayerSyncService.todayDateKey(date);
    final map = _isPartner ? _partnerLogs : _myLogs;
    final fallbackLvl = _isPartner ? _partnerCurrentLevel : _myCurrentLevel;
    return CalendarDaySummary.fromFirestoreMap(
      map[key],
      fallbackLevel: fallbackLvl,
    ).status;
  }

  CalendarDaySummary _summaryForDate(DateTime date) {
    if (!_useFirestore) {
      return CalendarProgressRepository.summaryFor(
        date: date,
        isPartner: _isPartner,
      );
    }
    final key = PrayerSyncService.todayDateKey(date);
    final map = _isPartner ? _partnerLogs : _myLogs;
    final fallbackLvl = _isPartner ? _partnerCurrentLevel : _myCurrentLevel;
    return CalendarDaySummary.fromFirestoreMap(
      map[key],
      fallbackLevel: fallbackLvl,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _ambientController.stop();
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _myLogsSub?.cancel();
    _userSub?.cancel();
    _partnerLogsSub?.cancel();
    _ambientController.dispose();
    super.dispose();
  }

  void _changeMonth(int delta) {
    setState(() {
      final next = DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
      final maxDays = DateUtils.getDaysInMonth(next.year, next.month);
      final clampedDay = math.min(_selectedDate.day, maxDays);
      _focusedMonth = next;
      _selectedDate = DateTime(next.year, next.month, clampedDay);
    });
  }

  void _handleBack() {
    if (widget.onBackTap != null) {
      widget.onBackTap!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summaryForDate(_selectedDate);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF060014),
        body: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _backdropPainter,
                isComplex: true,
                willChange: true,
              ),
            ),
            Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: _CalendarTopBar(onBackTap: _handleBack),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final h = constraints.maxHeight;
                      final horizontalMargin = math.max(
                        w * 0.036,
                        (w - 460) * 0.5,
                      );
                      final topSpacer = math.max(h * 0.105, 64.0);
                      final gap = (h * 0.015).clamp(10.0, 15.0);

                      return ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          scrollbars: false,
                        ),
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            horizontalMargin,
                            topSpacer,
                            horizontalMargin,
                            math.max(h * 0.035, 22.0),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _CalendarModeToggle(
                                isPartner: _isPartner,
                                onChanged: (val) =>
                                    setState(() => _isPartner = val),
                              ),
                              SizedBox(height: gap),
                              _CalendarGridCard(
                                focusedMonth: _focusedMonth,
                                selectedDate: _selectedDate,
                                isPartner: _isPartner,
                                monthNames: _monthNames,
                                weekdays: _weekdays,
                                statusResolver: _statusForDate,
                                onPrevMonth: () => _changeMonth(-1),
                                onNextMonth: () => _changeMonth(1),
                                onSelectDay: (day) {
                                  setState(() => _selectedDate = day);
                                },
                              ),
                              SizedBox(height: gap),
                              _DaySummaryCard(
                                selectedDate: _selectedDate,
                                monthLabel:
                                    _shortMonthNames[_selectedDate.month - 1],
                                isPartner: _isPartner,
                                summary: summary,
                              ),
                              SizedBox(height: gap),
                              const _CalendarQuoteCard(),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarTopBar extends StatelessWidget {
  const _CalendarTopBar({required this.onBackTap});

  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final titleSize = (screenW * 0.072).clamp(22.0, 29.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        children: [
          _GlassCircleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: onBackTap,
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'My Progress',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: titleSize,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  shadows: const [
                    Shadow(
                      color: Color(0x66D68BFF),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
          _GlassCircleButton(
            icon: Icons.event_available_rounded,
            isHighlighted: true,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({
    required this.icon,
    required this.onTap,
    this.isHighlighted = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isHighlighted
              ? const [Color(0x995B1BA6), Color(0x88330B66)]
              : const [Color(0x8043147A), Color(0x70240848)],
        ),
        border: Border.all(
          color: const Color(0x88E6C8FF),
          width: 1.15,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x778C28F2),
            blurRadius: 16,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor: const Color(0x33FFFFFF),
          child: Center(
            child: Icon(icon, color: Colors.white, size: 19),
          ),
        ),
      ),
    );
  }
}

class _CalendarModeToggle extends StatelessWidget {
  const _CalendarModeToggle({
    required this.isPartner,
    required this.onChanged,
  });

  final bool isPartner;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          height: 46,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: const Color(0x7823074D),
            border: Border.all(
              color: const Color(0x66E4C8FF),
              width: 1.15,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x668D24F2),
                blurRadius: 18,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _ToggleSegment(
                  label: 'My Calendar',
                  icon: Icons.person,
                  active: !isPartner,
                  onTap: () => onChanged(false),
                ),
              ),
              Expanded(
                child: _ToggleSegment(
                  label: "Partner's Calendar",
                  icon: Icons.group,
                  active: isPartner,
                  onTap: () => onChanged(true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFBA4CFF),
                    Color(0xFF8C1AFF),
                    Color(0xFF6408CF),
                  ],
                )
              : null,
          border: active
              ? Border.all(color: const Color(0xDDF6DBFF), width: 1.2)
              : null,
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0x999F2EFF),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 17),
              const SizedBox(width: 6),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: active ? Colors.white : const Color(0xDCE8DAF8),
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarGridCard extends StatelessWidget {
  const _CalendarGridCard({
    required this.focusedMonth,
    required this.selectedDate,
    required this.isPartner,
    required this.monthNames,
    required this.weekdays,
    required this.statusResolver,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectDay,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final bool isPartner;
  final List<String> monthNames;
  final List<String> weekdays;
  final CalendarDayStatus Function(DateTime date) statusResolver;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final leadingCount = firstDay.weekday % 7; // Sunday = 0
    final daysInMonth = DateUtils.getDaysInMonth(
      focusedMonth.year,
      focusedMonth.month,
    );
    final totalCells = (leadingCount + daysInMonth) <= 35 ? 35 : 42;
    final prevMonth = DateTime(focusedMonth.year, focusedMonth.month - 1, 1);
    final daysInPrevMonth = DateUtils.getDaysInMonth(
      prevMonth.year,
      prevMonth.month,
    );

    final cells = List<_CalendarCellData>.generate(totalCells, (index) {
      if (index < leadingCount) {
        final day = daysInPrevMonth - leadingCount + index + 1;
        return _CalendarCellData(
          date: DateTime(prevMonth.year, prevMonth.month, day),
          inMonth: false,
        );
      }
      final dayNumber = index - leadingCount + 1;
      if (dayNumber <= daysInMonth) {
        return _CalendarCellData(
          date: DateTime(focusedMonth.year, focusedMonth.month, dayNumber),
          inMonth: true,
        );
      }
      final nextMonthDay = dayNumber - daysInMonth;
      return _CalendarCellData(
        date: DateTime(focusedMonth.year, focusedMonth.month + 1, nextMonthDay),
        inMonth: false,
      );
    });

    final monthLabel = '${monthNames[focusedMonth.month - 1]} ${focusedMonth.year}';
    final cellSize = ((screenW - 76) / 7).clamp(28.0, 42.0);

    return CosmicGlassCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onPrevMonth,
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                splashRadius: 20,
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    monthLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                splashRadius: 20,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final wd in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      wd,
                      style: const TextStyle(
                        color: Color(0xEAE6DAF6),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var row = 0; row < totalCells ~/ 7; row++) ...[
            if (row > 0) const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: Center(
                      child: _DayCircleCell(
                        data: cells[row * 7 + col],
                        size: cellSize,
                        isSelected: cells[row * 7 + col].inMonth &&
                            DateUtils.isSameDay(
                              cells[row * 7 + col].date,
                              selectedDate,
                            ),
                        status: statusResolver(cells[row * 7 + col].date),
                        onTap: cells[row * 7 + col].inMonth
                            ? () => onSelectDay(cells[row * 7 + col].date)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0x00FFFFFF),
                  Color(0x44E4C8FF),
                  Color(0x00FFFFFF),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const _CalendarLegendRow(),
        ],
      ),
    );
  }
}

class _CalendarCellData {
  const _CalendarCellData({
    required this.date,
    required this.inMonth,
  });

  final DateTime date;
  final bool inMonth;
}

class _DayCircleCell extends StatelessWidget {
  const _DayCircleCell({
    required this.data,
    required this.size,
    required this.isSelected,
    required this.status,
    this.onTap,
  });

  final _CalendarCellData data;
  final double size;
  final bool isSelected;
  final CalendarDayStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!data.inMonth) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0x55220845),
          border: Border.all(color: const Color(0x339E68D8), width: 1.0),
        ),
        child: Text(
          '${data.date.day}',
          style: const TextStyle(
            color: Color(0x88B89ED8),
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    final Color borderColor;
    final Color fillColor;
    final Color glowColor;

    if (isSelected) {
      borderColor = const Color(0xFFFFFFFF);
      fillColor = const Color(0xCC5E16C8);
      glowColor = const Color(0xEEB64CFF);
    } else {
      switch (status) {
        case CalendarDayStatus.perfect:
          borderColor = const Color(0xFF00F080);
          fillColor = const Color(0x66064A32);
          glowColor = const Color(0x8800E676);
        case CalendarDayStatus.late:
          borderColor = const Color(0xFFFFC838);
          fillColor = const Color(0x66583604);
          glowColor = const Color(0x88FFB300);
        case CalendarDayStatus.missed:
          borderColor = const Color(0xFFFF4D6A);
          fillColor = const Color(0x665B0A24);
          glowColor = const Color(0x88FF4060);
        case CalendarDayStatus.empty:
          borderColor = const Color(0x44B89ED8);
          fillColor = const Color(0x33220845);
          glowColor = Colors.transparent;
      }
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fillColor,
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2.2 : 1.7,
          ),
          boxShadow: [
            BoxShadow(
              color: glowColor,
              blurRadius: isSelected ? 14 : 9,
              spreadRadius: isSelected ? 1.5 : 0,
            ),
          ],
        ),
        child: Text(
          '${data.date.day}',
          style: TextStyle(
            color: Colors.white,
            fontSize: (size * 0.40).clamp(12.5, 15.5),
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _CalendarLegendRow extends StatelessWidget {
  const _CalendarLegendRow();

  @override
  Widget build(BuildContext context) {
    return const FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _LegendItem(
            dotColor: Color(0xFF00F080),
            label: 'Perfect',
          ),
          _LegendDivider(),
          _LegendItem(
            dotColor: Color(0xFFFFC838),
            label: 'Late',
          ),
          _LegendDivider(),
          _LegendItem(
            dotColor: Color(0xFFFF4D6A),
            label: 'Missed',
          ),
          _LegendDivider(),
          _LegendItem(
            dotColor: Color(0xFFBF66FF),
            label: 'Selected Day',
            isStar: true,
          ),
        ],
      ),
    );
  }
}

class _LegendDivider extends StatelessWidget {
  const _LegendDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 13,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: const Color(0x44E4C8FF),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.dotColor,
    required this.label,
    this.isStar = false,
  });

  final Color dotColor;
  final String label;
  final bool isStar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isStar)
          Icon(
            Icons.star_rounded,
            color: dotColor,
            size: 16,
            shadows: [Shadow(color: dotColor, blurRadius: 8)],
          )
        else
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withValues(alpha: 0.75),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xEEF0E6FF),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _DaySummaryCard extends StatelessWidget {
  const _DaySummaryCard({
    required this.selectedDate,
    required this.monthLabel,
    required this.isPartner,
    required this.summary,
  });

  final DateTime selectedDate;
  final String monthLabel;
  final bool isPartner;
  final CalendarDaySummary summary;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final archW = (screenW * 0.175).clamp(62.0, 78.0);

    return CosmicGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: archW,
            height: archW * 1.15,
            child: CustomPaint(
              painter: const PrayerArchBorderPainter(isInteractive: false),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${selectedDate.day}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    monthLabel,
                    style: const TextStyle(
                      color: Color(0xFFE6DAF8),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 1,
            height: 68,
            color: const Color(0x38E4C8FF),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    isPartner ? "Partner's Day Summary" : 'Your Day Summary',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                if (summary.isEmpty)
                  Text(
                    'No record for this day',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 12.5,
                    ),
                  )
                else ...[
                  for (var i = 0; i < summary.lines.length; i++) ...[
                    if (i > 0) const SizedBox(height: 4),
                    _SummaryLine(
                      icon: summary.lines[i].isMissed
                          ? Icons.close_rounded
                          : (summary.lines[i].isWarning
                              ? Icons.access_time_filled_rounded
                              : Icons.check_rounded),
                      badgeColor: summary.lines[i].isMissed
                          ? const Color(0xFFFF4D6A)
                          : (summary.lines[i].isWarning
                              ? const Color(0xFFFFC838)
                              : const Color(0xFF00E676)),
                      text: summary.lines[i].text,
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: (screenW * 0.25).clamp(84.0, 108.0),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: const Color(0x66270952),
              border: Border.all(
                color: const Color(0x66E4C8FF),
                width: 1.0,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 34,
                  height: 30,
                  child: CustomPaint(painter: RisingBarsTrendPainter()),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    summary.isEmpty ? 'No Data' : summary.encouragement,
                    maxLines: 1,
                    style: TextStyle(
                      color: summary.isEmpty
                          ? Colors.white.withValues(alpha: 0.6)
                          : Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.icon,
    required this.badgeColor,
    required this.text,
  });

  final IconData icon;
  final Color badgeColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: badgeColor,
            boxShadow: [
              BoxShadow(
                color: badgeColor.withValues(alpha: 0.65),
                blurRadius: 6,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 10.5),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xEEE8DCF8),
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}

class _CalendarQuoteCard extends StatelessWidget {
  const _CalendarQuoteCard();

  @override
  Widget build(BuildContext context) {
    return CosmicGlassCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: CustomPaint(
          painter: const QuotePalmLandscapePainter(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const SizedBox(
                  width: 38,
                  height: 28,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Color(0xFFF3EAFF),
                      BlendMode.srcIn,
                    ),
                    child: CustomPaint(
                      painter: GoldMosqueDividerIconPainter(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 1,
                  height: 46,
                  color: const Color(0x44E4C8FF),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '“Indeed, Allah is with those\nwho are mindful of Him.”',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontStyle: FontStyle.italic,
                          fontSize: 14.5,
                          height: 1.28,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '— Al-Baqarah 2:153',
                        style: TextStyle(
                          color: Color(0xD8DFD2F2),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
