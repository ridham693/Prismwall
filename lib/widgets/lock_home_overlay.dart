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

class LockScreenOverlay extends StatelessWidget {
  const LockScreenOverlay({
    super.key,
    required this.clockStyle,
    required this.useDarkInk,
    this.compact = false,
    this.widgetRow = LockWidgetRow.iosClassic,
    this.notchStyle = NotchPreviewStyle.dynamicIsland,
    this.clockTint,
  });

  final ClockStyle clockStyle;
  final bool useDarkInk;
  final bool compact;
  final LockWidgetRow widgetRow;
  final NotchPreviewStyle notchStyle;
  final Color? clockTint;

  @override
  Widget build(BuildContext context) {
    final ink = clockTint ?? (useDarkInk ? const Color(0xFF1A1917) : Colors.white);
    final subInk = ink.withValues(alpha: 0.78);
    final timeScale = compact ? 0.36 : 1.0;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!compact && notchStyle != NotchPreviewStyle.none)
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: notchStyle == NotchPreviewStyle.dynamicIsland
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
              compact ? 10 : 24,
              compact ? 14 : 62,
              compact ? 10 : 24,
              compact ? 14 : 156,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: compact ? 10 : 15,
                  color: subInk,
                ),
                SizedBox(height: compact ? 4 : 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Saturday, Dec 26',
                    style: TextStyle(
                      color: subInk,
                      fontSize: compact ? 8.5 : 14,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 2 : 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _buildClock(ink, timeScale),
                ),
                if (!compact && widgetRow != LockWidgetRow.none) ...[
                  const SizedBox(height: 14),
                  _LockWidgetsStrip(
                    row: widgetRow,
                    ink: ink,
                    useDarkInk: useDarkInk,
                  ),
                ],
                const Spacer(),
                if (!compact)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QuickActionBubble(
                        icon: Icons.flashlight_on_rounded,
                        useDarkInk: useDarkInk,
                      ),
                      _QuickActionBubble(
                        icon: Icons.camera_alt_outlined,
                        useDarkInk: useDarkInk,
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

  Widget _buildClock(Color ink, double scale) {
    switch (clockStyle) {
      case ClockStyle.minimal:
        return Text(
          '09:41',
          style: TextStyle(
            color: ink,
            fontSize: 76 * scale,
            fontWeight: FontWeight.w300,
            letterSpacing: -3.2 * scale,
            height: 0.98,
          ),
        );
      case ClockStyle.stacked:
        return Column(
          children: [
            Text(
              '09',
              style: TextStyle(
                color: ink,
                fontSize: 66 * scale,
                fontWeight: FontWeight.w800,
                letterSpacing: -2.0 * scale,
                height: 0.88,
              ),
            ),
            Text(
              '41',
              style: TextStyle(
                color: ink.withValues(alpha: 0.82),
                fontSize: 66 * scale,
                fontWeight: FontWeight.w800,
                letterSpacing: -2.0 * scale,
                height: 0.88,
              ),
            ),
          ],
        );
      case ClockStyle.serif:
        return Text(
          '09:41',
          style: TextStyle(
            color: ink,
            fontSize: 68 * scale,
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w400,
            letterSpacing: 1.5 * scale,
            height: 1.0,
          ),
        );
      case ClockStyle.rounded:
        return Text(
          '9:41',
          style: TextStyle(
            color: ink,
            fontSize: 82 * scale,
            fontWeight: FontWeight.w700,
            letterSpacing: -2.4 * scale,
            height: 0.96,
          ),
        );
      case ClockStyle.outline:
        return Text(
          '09:41',
          style: TextStyle(
            fontSize: 74 * scale,
            fontWeight: FontWeight.w800,
            letterSpacing: -2.0 * scale,
            height: 0.98,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = (2.4 * scale).clamp(1.0, 2.8)
              ..color = ink,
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
                color: useDarkInk
                    ? Colors.white.withValues(alpha: 0.36)
                    : Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(28 * scale),
                border: Border.all(
                  color: useDarkInk
                      ? Colors.black.withValues(alpha: 0.12)
                      : Colors.white.withValues(alpha: 0.24),
                ),
              ),
              child: Text(
                '09:41',
                style: TextStyle(
                  color: ink,
                  fontSize: 52 * scale,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1.5 * scale,
                  height: 1.0,
                ),
              ),
            ),
          ),
        );
    }
  }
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
    final items = switch (row) {
      LockWidgetRow.none => <(IconData, String)>[],
      LockWidgetRow.weatherBattery => [
          (Icons.wb_sunny_outlined, '24°'),
          (Icons.battery_charging_full_rounded, '92%'),
        ],
      LockWidgetRow.calendarSteps => [
          (Icons.calendar_today_rounded, 'SAT 26'),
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
                            'SAT · DEC 26',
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
