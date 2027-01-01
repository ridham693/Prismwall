import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/app_design_theme.dart';

enum PreviewMode {
  clean,
  lockScreen,
  homeScreen,
}

extension PreviewModeX on PreviewMode {
  String get label => switch (this) {
        PreviewMode.clean => 'Clean',
        PreviewMode.lockScreen => 'Lock',
        PreviewMode.homeScreen => 'Home',
      };
}

class LockScreenOverlay extends StatefulWidget {
  const LockScreenOverlay({
    super.key,
    required this.clockStyle,
    required this.useDarkInk,
    this.compact = false,
    this.widgetRow = LockWidgetRow.iosClassic,
    this.notchStyle = NotchPreviewStyle.dynamicIsland,
    this.clockTint,
    this.clockFont = ClockFontFamily.clean,
    this.clockTimeMode = ClockTimeMode.live,
    this.customClockTime = const TimeOfDay(hour: 9, minute: 41),
    this.use24Hour = false,
    this.showSeconds = false,
    this.clockScale = 1.0,
    this.clockOpacity = 1.0,
    this.clockAlign = ClockAlign.center,
    this.dateFormat = ClockDateFormat.full,
    this.customBanner = '',
    this.clockEffect = ClockEffect.shadow,
  });

  final ClockStyle clockStyle;
  final bool useDarkInk;
  final bool compact;
  final LockWidgetRow widgetRow;
  final NotchPreviewStyle notchStyle;
  final Color? clockTint;
  final ClockFontFamily clockFont;
  final ClockTimeMode clockTimeMode;
  final TimeOfDay customClockTime;
  final bool use24Hour;
  final bool showSeconds;
  final double clockScale;
  final double clockOpacity;
  final ClockAlign clockAlign;
  final ClockDateFormat dateFormat;
  final String customBanner;
  final ClockEffect clockEffect;

  @override
  State<LockScreenOverlay> createState() => _LockScreenOverlayState();
}

class _LockScreenOverlayState extends State<LockScreenOverlay> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant LockScreenOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clockTimeMode != widget.clockTimeMode ||
        oldWidget.showSeconds != widget.showSeconds ||
        oldWidget.compact != widget.compact) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!widget.compact && widget.clockTimeMode == ClockTimeMode.live) {
      final interval = widget.showSeconds
          ? const Duration(seconds: 1)
          : const Duration(seconds: 15);
      _timer = Timer.periodic(interval, (_) {
        if (mounted) {
          setState(() => _now = DateTime.now());
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  (int hour, int minute, int second) _resolveTime() {
    return switch (widget.clockTimeMode) {
      ClockTimeMode.live => (_now.hour, _now.minute, _now.second),
      ClockTimeMode.preset => (9, 41, 0),
      ClockTimeMode.custom =>
        (widget.customClockTime.hour, widget.customClockTime.minute, 0),
    };
  }

  String _formatHour(int h24) {
    if (widget.use24Hour) return h24.toString().padLeft(2, '0');
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return widget.clockStyle == ClockStyle.rounded
        ? '$h12'
        : h12.toString().padLeft(2, '0');
  }

  String _formatTimeString(int h24, int minute, int second) {
    final hh = _formatHour(h24);
    final mm = minute.toString().padLeft(2, '0');
    if (widget.showSeconds && !widget.compact) {
      final ss = second.toString().padLeft(2, '0');
      return '$hh:$mm:$ss';
    }
    return '$hh:$mm';
  }

  String _formatDateText() {
    if (widget.dateFormat == ClockDateFormat.customText) {
      final trimmed = widget.customBanner.trim();
      return trimmed.isEmpty ? 'PrismWall Studio' : trimmed;
    }
    const weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    const weekdaysShort = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const monthsUpper = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    final wd = _now.weekday - 1;
    final m = _now.month - 1;
    return switch (widget.dateFormat) {
      ClockDateFormat.full => '${weekdays[wd]}, ${months[m]} ${_now.day}',
      ClockDateFormat.short => '${weekdaysShort[wd]} ${_now.day} ${monthsUpper[m]}',
      ClockDateFormat.numeric =>
        '${_now.day.toString().padLeft(2, '0')} / ${_now.month.toString().padLeft(2, '0')} / ${_now.year}',
      ClockDateFormat.customText => widget.customBanner,
    };
  }

  List<Shadow>? _buildShadows(Color ink) {
    return switch (widget.clockEffect) {
      ClockEffect.none || ClockEffect.glass => null,
      ClockEffect.shadow => [
          Shadow(
            color: (widget.useDarkInk ? Colors.white : Colors.black)
                .withValues(alpha: 0.46),
            blurRadius: 14,
            offset: const Offset(0, 3),
          ),
        ],
      ClockEffect.glow => [
          Shadow(color: ink.withValues(alpha: 0.85), blurRadius: 18),
          Shadow(color: ink.withValues(alpha: 0.45), blurRadius: 34),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final baseInk =
        widget.clockTint ?? (widget.useDarkInk ? const Color(0xFF1A1917) : Colors.white);
    final ink = baseInk.withValues(alpha: widget.clockOpacity.clamp(0.4, 1.0));
    final subInk = ink.withValues(alpha: (widget.clockOpacity * 0.82).clamp(0.35, 0.92));
    final scale = (widget.compact ? 0.36 : 1.0) * widget.clockScale;
    final (h, m, s) = _resolveTime();
    final timeText = _formatTimeString(h, m, s);

    Widget clockWidget = _buildClock(ink, scale, h, m, s, timeText);
    if (widget.clockEffect == ClockEffect.glass &&
        widget.clockStyle != ClockStyle.pill &&
        !widget.compact) {
      clockWidget = ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: widget.useDarkInk
                  ? Colors.white.withValues(alpha: 0.32)
                  : Colors.black.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: widget.useDarkInk
                    ? Colors.black.withValues(alpha: 0.12)
                    : Colors.white.withValues(alpha: 0.22),
              ),
            ),
            child: clockWidget,
          ),
        ),
      );
    }

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!widget.compact && widget.notchStyle != NotchPreviewStyle.none)
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: widget.notchStyle == NotchPreviewStyle.dynamicIsland
                    ? Container(
                        width: 106,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(18),
                        ),
                      )
                    : Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              widget.compact ? 10 : 24,
              widget.compact ? 14 : 62,
              widget.compact ? 10 : 24,
              widget.compact ? 14 : 156,
            ),
            child: Column(
              crossAxisAlignment: widget.clockAlign.crossAxis,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: widget.compact ? 10 : 15,
                  color: subInk,
                ),
                SizedBox(height: widget.compact ? 4 : 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatDateText(),
                    style: TextStyle(
                      color: subInk,
                      fontFamily: widget.clockFont.fontFamily,
                      fontSize: widget.compact ? 8.5 : 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.2,
                      shadows: _buildShadows(ink),
                    ),
                  ),
                ),
                SizedBox(height: widget.compact ? 2 : 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: clockWidget,
                ),
                if (!widget.compact && widget.widgetRow != LockWidgetRow.none) ...[
                  const SizedBox(height: 14),
                  _LockWidgetsStrip(
                    row: widget.widgetRow,
                    ink: ink,
                    useDarkInk: widget.useDarkInk,
                  ),
                ],
                const Spacer(),
                if (!widget.compact)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QuickActionBubble(
                        icon: Icons.flashlight_on_rounded,
                        useDarkInk: widget.useDarkInk,
                      ),
                      _QuickActionBubble(
                        icon: Icons.camera_alt_outlined,
                        useDarkInk: widget.useDarkInk,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClock(
    Color ink,
    double scale,
    int hour,
    int minute,
    int second,
    String timeText,
  ) {
    final font = widget.clockFont;
    final shadows = _buildShadows(ink);
    final ff = font.fontFamily;

    switch (widget.clockStyle) {
      case ClockStyle.minimal:
        return Text(
          timeText,
          style: TextStyle(
            color: ink,
            fontFamily: ff,
            fontSize: 74 * scale,
            fontWeight: font.adjustWeight(FontWeight.w300),
            letterSpacing: font.adjustSpacing(-3.0) * scale,
            height: 0.98,
            shadows: shadows,
          ),
        );
      case ClockStyle.stacked:
        final hh = _formatHour(hour);
        final mm = minute.toString().padLeft(2, '0');
        return Column(
          children: [
            Text(
              hh,
              style: TextStyle(
                color: ink,
                fontFamily: ff,
                fontSize: 64 * scale,
                fontWeight: font.adjustWeight(FontWeight.w800),
                letterSpacing: font.adjustSpacing(-2.0) * scale,
                height: 0.88,
                shadows: shadows,
              ),
            ),
            Text(
              mm,
              style: TextStyle(
                color: ink.withValues(alpha: (widget.clockOpacity * 0.8).clamp(0.3, 1.0)),
                fontFamily: ff,
                fontSize: 64 * scale,
                fontWeight: font.adjustWeight(FontWeight.w800),
                letterSpacing: font.adjustSpacing(-2.0) * scale,
                height: 0.88,
                shadows: shadows,
              ),
            ),
          ],
        );
      case ClockStyle.serif:
        return Text(
          timeText,
          style: TextStyle(
            color: ink,
            fontSize: 66 * scale,
            fontFamily: font == ClockFontFamily.clean ? 'Georgia' : ff,
            fontWeight: font.adjustWeight(FontWeight.w400),
            letterSpacing: font.adjustSpacing(1.5) * scale,
            height: 1.0,
            shadows: shadows,
          ),
        );
      case ClockStyle.rounded:
        return Text(
          timeText,
          style: TextStyle(
            color: ink,
            fontFamily: ff,
            fontSize: 78 * scale,
            fontWeight: font.adjustWeight(FontWeight.w700),
            letterSpacing: font.adjustSpacing(-2.2) * scale,
            height: 0.96,
            shadows: shadows,
          ),
        );
      case ClockStyle.outline:
        return Text(
          timeText,
          style: TextStyle(
            fontFamily: ff,
            fontSize: 72 * scale,
            fontWeight: font.adjustWeight(FontWeight.w800),
            letterSpacing: font.adjustSpacing(-2.0) * scale,
            height: 0.98,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = (2.4 * scale).clamp(1.0, 3.0)
              ..color = ink,
          ),
        );
      case ClockStyle.neon:
        return Text(
          timeText,
          style: TextStyle(
            color: Color.lerp(ink, Colors.white, 0.35)!,
            fontFamily: ff,
            fontSize: 70 * scale,
            fontWeight: font.adjustWeight(FontWeight.w700),
            letterSpacing: font.adjustSpacing(1.6) * scale,
            height: 1.0,
            shadows: [
              Shadow(color: ink, blurRadius: 10 * scale),
              Shadow(color: ink, blurRadius: 24 * scale),
              Shadow(color: ink.withValues(alpha: 0.65), blurRadius: 42 * scale),
            ],
          ),
        );
      case ClockStyle.analog:
        final dialSize = 132 * scale;
        return SizedBox(
          width: dialSize,
          height: dialSize,
          child: CustomPaint(
            painter: _AnalogClockPainter(
              hour: hour,
              minute: minute,
              second: second,
              showSeconds: widget.showSeconds && !widget.compact,
              ink: ink,
              useDarkInk: widget.useDarkInk,
            ),
          ),
        );
      case ClockStyle.pill:
        return ClipRRect(
          borderRadius: BorderRadius.circular(28 * scale),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 24 * scale,
                vertical: 10 * scale,
              ),
              decoration: BoxDecoration(
                color: widget.useDarkInk
                    ? Colors.white.withValues(alpha: 0.36)
                    : Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(28 * scale),
                border: Border.all(
                  color: widget.useDarkInk
                      ? Colors.black.withValues(alpha: 0.12)
                      : Colors.white.withValues(alpha: 0.24),
                ),
              ),
              child: Text(
                timeText,
                style: TextStyle(
                  color: ink,
                  fontFamily: ff,
                  fontSize: 52 * scale,
                  fontWeight: font.adjustWeight(FontWeight.w600),
                  letterSpacing: font.adjustSpacing(-1.5) * scale,
                  height: 1.0,
                ),
              ),
            ),
          ),
        );
    }
  }
}

class _AnalogClockPainter extends CustomPainter {
  const _AnalogClockPainter({
    required this.hour,
    required this.minute,
    required this.second,
    required this.showSeconds,
    required this.ink,
    required this.useDarkInk,
  });

  final int hour;
  final int minute;
  final int second;
  final bool showSeconds;
  final Color ink;
  final bool useDarkInk;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = (useDarkInk ? Colors.white : Colors.black).withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = ink.withValues(alpha: 0.8),
    );

    // Hour ticks
    for (var i = 0; i < 12; i++) {
      final a = (i / 12) * math.pi * 2 - math.pi / 2;
      final isQuarter = i % 3 == 0;
      final p1 = c + Offset(math.cos(a) * (r - (isQuarter ? 12 : 7)), math.sin(a) * (r - (isQuarter ? 12 : 7)));
      final p2 = c + Offset(math.cos(a) * (r - 3), math.sin(a) * (r - 3));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..strokeWidth = isQuarter ? 2.4 : 1.3
          ..strokeCap = StrokeCap.round
          ..color = ink.withValues(alpha: isQuarter ? 0.95 : 0.55),
      );
    }

    // Hour hand
    final hAngle = ((hour % 12) + minute / 60) / 12 * math.pi * 2 - math.pi / 2;
    canvas.drawLine(
      c,
      c + Offset(math.cos(hAngle) * (r * 0.52), math.sin(hAngle) * (r * 0.52)),
      Paint()
        ..strokeWidth = 3.8
        ..strokeCap = StrokeCap.round
        ..color = ink,
    );

    // Minute hand
    final mAngle = (minute + second / 60) / 60 * math.pi * 2 - math.pi / 2;
    canvas.drawLine(
      c,
      c + Offset(math.cos(mAngle) * (r * 0.74), math.sin(mAngle) * (r * 0.74)),
      Paint()
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = ink,
    );

    // Second hand
    if (showSeconds) {
      final sAngle = second / 60 * math.pi * 2 - math.pi / 2;
      canvas.drawLine(
        c,
        c + Offset(math.cos(sAngle) * (r * 0.80), math.sin(sAngle) * (r * 0.80)),
        Paint()
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFF6B5B),
      );
    }

    canvas.drawCircle(c, 3.6, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(covariant _AnalogClockPainter oldDelegate) =>
      oldDelegate.hour != hour ||
      oldDelegate.minute != minute ||
      oldDelegate.second != second ||
      oldDelegate.ink != ink ||
      oldDelegate.showSeconds != showSeconds;
}

class _LockWidgetsStrip extends StatelessWidget {
  const _LockWidgetsStrip({
    required this.row,
    required this.ink,
    required this.useDarkInk,
  });

  final LockWidgetRow row;
  final Color ink;
  final bool useDarkInk;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const wdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final dateShort = '${wdays[now.weekday - 1]} ${now.day}';
    final items = switch (row) {
      LockWidgetRow.none => <(IconData, String)>[],
      LockWidgetRow.weatherBattery => [
          (Icons.wb_sunny_outlined, '24°'),
          (Icons.battery_charging_full_rounded, '92%'),
        ],
      LockWidgetRow.calendarSteps => [
          (Icons.calendar_today_rounded, dateShort),
          (Icons.directions_walk_rounded, '6.4k'),
        ],
      LockWidgetRow.iosClassic => [
          (Icons.wb_sunny_outlined, '24°'),
          (Icons.battery_charging_full_rounded, '92%'),
          (Icons.directions_walk_rounded, '6.4k'),
        ],
    };

    final glassBg = useDarkInk
        ? Colors.white.withValues(alpha: 0.34)
        : Colors.black.withValues(alpha: 0.26);
    final glassBorder = useDarkInk
        ? Colors.black.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.20);

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (final (icon, label) in items)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: glassBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: glassBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 13, color: ink),
                    const SizedBox(width: 5),
                    Text(
                      label,
                      style: TextStyle(
                        color: ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickActionBubble extends StatelessWidget {
  const _QuickActionBubble({
    required this.icon,
    required this.useDarkInk,
  });

  final IconData icon;
  final bool useDarkInk;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: useDarkInk
                ? Colors.white.withValues(alpha: 0.45)
                : Colors.black.withValues(alpha: 0.34),
            border: Border.all(
              color: useDarkInk
                  ? Colors.black.withValues(alpha: 0.12)
                  : Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: useDarkInk ? const Color(0xFF1A1917) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class HomeScreenOverlay extends StatelessWidget {
  const HomeScreenOverlay({
    super.key,
    required this.useDarkInk,
  });

  final bool useDarkInk;

  static const _apps = [
    ('Weather', Icons.wb_sunny_outlined, Color(0xFFE0A458)),
    ('Calendar', Icons.calendar_today_rounded, Color(0xFF6B8E9B)),
    ('Photos', Icons.photo_library_outlined, Color(0xFFC47A65)),
    ('Camera', Icons.camera_alt_outlined, Color(0xFF535B63)),
    ('Notes', Icons.edit_note_rounded, Color(0xFFD6B96E)),
    ('Music', Icons.music_note_rounded, Color(0xFF588A77)),
    ('Maps', Icons.map_outlined, Color(0xFF4F7B91)),
    ('Clock', Icons.schedule_rounded, Color(0xFF3E424A)),
  ];

  @override
  Widget build(BuildContext context) {
    final labelColor = useDarkInk ? const Color(0xFF1A1917) : Colors.white;
    final glassBg = useDarkInk
        ? Colors.white.withValues(alpha: 0.42)
        : Colors.black.withValues(alpha: 0.28);
    final glassBorder = useDarkInk
        ? Colors.black.withValues(alpha: 0.1)
        : Colors.white.withValues(alpha: 0.18);

    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 66, 22, 128),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: glassBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: glassBorder),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            () {
                              final now = DateTime.now();
                              const wdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
                              const mons = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
                              return '${wdays[now.weekday - 1]} · ${mons[now.month - 1]} ${now.day}';
                            }(),
                            style: TextStyle(
                              color: labelColor.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '24° Clear',
                            style: TextStyle(
                              color: labelColor,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Icon(Icons.wb_sunny_outlined, color: labelColor, size: 28),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 4,
              mainAxisSpacing: 20,
              crossAxisSpacing: 16,
              childAspectRatio: 0.82,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (name, icon, tint) in _apps)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: tint.withValues(alpha: 0.9),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: Colors.white, size: 25),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: labelColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            Shadow(
                              color: useDarkInk
                                  ? Colors.white.withValues(alpha: 0.72)
                                  : Colors.black.withValues(alpha: 0.65),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: glassBg,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: glassBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      _DockIcon(icon: Icons.phone_rounded, color: Color(0xFF4D8F6B)),
                      _DockIcon(icon: Icons.chat_bubble_rounded, color: Color(0xFF5C8FA8)),
                      _DockIcon(icon: Icons.public_rounded, color: Color(0xFF3E596F)),
                      _DockIcon(icon: Icons.auto_awesome_rounded, color: Color(0xFFC47A65)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockIcon extends StatelessWidget {
  const _DockIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }
}
