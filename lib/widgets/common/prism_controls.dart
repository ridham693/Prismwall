import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../theme/app_design_theme.dart';

/// Shared section heading used across Studio, Sets, Saved, and Explore.
class PrismSectionHeader extends StatelessWidget {
  const PrismSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = AppStateScope.of(context).designTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Consistent pill/chip button with crisp contrast in both dark and light themes.
class PrismChip extends StatelessWidget {
  const PrismChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.dense = false,
    this.darkSurface = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool dense;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final radius = state.cornerStyle.chipRadius;

    final bg = selected
        ? (darkSurface ? Colors.white : theme.accent)
        : (darkSurface
            ? Colors.white.withValues(alpha: 0.12)
            : theme.surfaceElevated);
    final fg = selected
        ? (darkSurface ? Colors.black : theme.accentForeground)
        : (darkSurface ? Colors.white.withValues(alpha: 0.88) : theme.textSecondary);
    final border = selected
        ? Colors.transparent
        : (darkSurface
            ? Colors.white.withValues(alpha: 0.16)
            : theme.border);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 10 : 13,
          vertical: dense ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: dense ? 13 : 15, color: fg),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: dense ? 11.5 : 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Consistent slider row used in Preview, Studio, and Photo Editor.
class PrismSliderRow extends StatelessWidget {
  const PrismSliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.valueLabel,
    this.darkSurface = false,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String? valueLabel;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final theme = AppStateScope.of(context).designTheme;
    final labelColor = darkSurface ? Colors.white.withValues(alpha: 0.78) : theme.textSecondary;
    final valColor = darkSurface ? Colors.white : theme.textPrimary;
    final accent = darkSurface ? Colors.white : theme.accent;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: labelColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.8,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: accent,
                inactiveTrackColor: darkSurface
                    ? Colors.white.withValues(alpha: 0.2)
                    : theme.border,
                thumbColor: accent,
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              valueLabel ?? value.toStringAsFixed(2),
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable frosted-style circular icon button (no expensive BackdropFilter blur).
class PrismGlassIconButton extends StatelessWidget {
  const PrismGlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.active = false,
    this.activeColor,
    this.size = 42,
    this.iconSize = 20,
    this.darkSurface = true,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool active;
  final Color? activeColor;
  final double size;
  final double iconSize;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final theme = AppStateScope.of(context).designTheme;
    final bg = darkSurface
        ? Colors.black.withValues(alpha: 0.46)
        : theme.surfaceElevated;
    final border = darkSurface
        ? Colors.white.withValues(alpha: 0.20)
        : theme.border;
    final color = active
        ? (activeColor ?? const Color(0xFFFF7A6B))
        : (darkSurface ? Colors.white : theme.textPrimary);

    final btn = Material(
      color: bg,
      shape: CircleBorder(side: BorderSide(color: border)),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: color),
        ),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

/// Reusable front-clock & lock-screen customization panel used by both
/// WallpaperPreviewScreen and StudioScreen.
class ClockSettingsPanel extends StatefulWidget {
  const ClockSettingsPanel({
    super.key,
    this.darkSurface = false,
    this.showOsNotice = true,
  });

  final bool darkSurface;
  final bool showOsNotice;

  @override
  State<ClockSettingsPanel> createState() => _ClockSettingsPanelState();
}

class _ClockSettingsPanelState extends State<ClockSettingsPanel> {
  late TextEditingController _bannerController;

  static const _swatches = <(String, Color?)>[
    ('Auto', null),
    ('White', Colors.white),
    ('Ink', Color(0xFF1A1917)),
    ('Cyan', Color(0xFF67E8F9)),
    ('Gold', Color(0xFFFCD34D)),
    ('Coral', Color(0xFFFF8A7A)),
    ('Mint', Color(0xFF6EE7B7)),
    ('Violet', Color(0xFFC4B5FD)),
  ];

  @override
  void initState() {
    super.initState();
    _bannerController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (_bannerController.text != state.customClockBanner) {
      _bannerController.text = state.customClockBanner;
    }
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  Widget _miniLabel(String text, AppDesignTheme theme) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            color: widget.darkSurface
                ? Colors.white.withValues(alpha: 0.56)
                : theme.textTertiary,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _miniLabel('Clock Style', theme),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final s in ClockStyle.values) ...[
                PrismChip(
                  label: s.label,
                  selected: state.clockStyle == s,
                  dense: true,
                  darkSurface: widget.darkSurface,
                  onTap: () => state.setClockStyle(s),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        _miniLabel('Font Family', theme),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in ClockFontFamily.values) ...[
                PrismChip(
                  label: f.label,
                  selected: state.clockFont == f,
                  dense: true,
                  darkSurface: widget.darkSurface,
                  onTap: () => state.setClockFont(f),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        _miniLabel('Time Source & Format', theme),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final mode in ClockTimeMode.values)
              PrismChip(
                label: mode == ClockTimeMode.custom
                    ? 'Custom (${state.customClockTime.hour.toString().padLeft(2, '0')}:${state.customClockTime.minute.toString().padLeft(2, '0')})'
                    : mode.label,
                selected: state.clockTimeMode == mode,
                dense: true,
                darkSurface: widget.darkSurface,
                onTap: () async {
                  if (mode == ClockTimeMode.custom) {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: state.customClockTime,
                    );
                    if (picked != null) {
                      state.setCustomClockTime(picked);
                    }
                  } else {
                    state.setClockTimeMode(mode);
                  }
                },
              ),
            PrismChip(
              label: state.use24HourClock ? '24h' : '12h',
              selected: state.use24HourClock,
              dense: true,
              darkSurface: widget.darkSurface,
              onTap: () => state.setUse24HourClock(!state.use24HourClock),
            ),
            PrismChip(
              label: 'Seconds',
              selected: state.showClockSeconds,
              dense: true,
              darkSurface: widget.darkSurface,
              onTap: () => state.setShowClockSeconds(!state.showClockSeconds),
            ),
          ],
        ),
        const SizedBox(height: 8),
        PrismSliderRow(
          label: 'Size',
          value: state.clockScale,
          min: 0.72,
          max: 1.32,
          valueLabel: '${(state.clockScale * 100).round()}%',
          darkSurface: widget.darkSurface,
          onChanged: state.setClockScale,
        ),
        PrismSliderRow(
          label: 'Opacity',
          value: state.clockOpacity,
          min: 0.45,
          max: 1.0,
          valueLabel: '${(state.clockOpacity * 100).round()}%',
          darkSurface: widget.darkSurface,
          onChanged: state.setClockOpacity,
        ),
        _miniLabel('Alignment & Effect', theme),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final align in ClockAlign.values)
              PrismChip(
                label: align.label,
                selected: state.clockAlign == align,
                dense: true,
                darkSurface: widget.darkSurface,
                onTap: () => state.setClockAlign(align),
              ),
            for (final effect in ClockEffect.values)
              PrismChip(
                label: effect.label,
                selected: state.clockEffect == effect,
                dense: true,
                darkSurface: widget.darkSurface,
                onTap: () => state.setClockEffect(effect),
              ),
          ],
        ),
        _miniLabel('Color Tint', theme),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (name, color) in _swatches) ...[
                GestureDetector(
                  onTap: () => state.setClockTint(color),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: state.clockTint == color
                          ? (widget.darkSurface
                              ? Colors.white.withValues(alpha: 0.22)
                              : theme.accentSoft)
                          : (widget.darkSurface
                              ? Colors.white.withValues(alpha: 0.08)
                              : theme.surfaceElevated),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: state.clockTint == color
                            ? (widget.darkSurface ? Colors.white : theme.accent)
                            : (widget.darkSurface
                                ? Colors.white.withValues(alpha: 0.14)
                                : theme.border),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color ?? const Color(0xFF94A3B8),
                            gradient: color == null
                                ? const LinearGradient(
                                    colors: [Colors.white, Color(0xFF1A1917)],
                                  )
                                : null,
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          name,
                          style: TextStyle(
                            color: widget.darkSurface ? Colors.white : theme.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        _miniLabel('Date & Banner', theme),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final df in ClockDateFormat.values)
              PrismChip(
                label: df.label,
                selected: state.clockDateFormat == df,
                dense: true,
                darkSurface: widget.darkSurface,
                onTap: () => state.setClockDateFormat(df),
              ),
          ],
        ),
        if (state.clockDateFormat == ClockDateFormat.customText) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _bannerController,
            onChanged: state.setCustomClockBanner,
            style: TextStyle(
              color: widget.darkSurface ? Colors.white : theme.textPrimary,
              fontSize: 13,
            ),
            decoration: InputDecoration(
              hintText: 'Custom lock screen banner...',
              hintStyle: TextStyle(
                color: widget.darkSurface
                    ? Colors.white.withValues(alpha: 0.45)
                    : theme.textTertiary,
                fontSize: 12.5,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              filled: true,
              fillColor: widget.darkSurface
                  ? Colors.white.withValues(alpha: 0.08)
                  : theme.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: widget.darkSurface
                      ? Colors.white.withValues(alpha: 0.16)
                      : theme.border,
                ),
              ),
            ),
          ),
        ],
        _miniLabel('Widgets & Notch', theme),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final row in LockWidgetRow.values)
              PrismChip(
                label: row.label,
                selected: state.lockWidgetRow == row,
                dense: true,
                darkSurface: widget.darkSurface,
                onTap: () => state.setLockWidgetRow(row),
              ),
            for (final n in NotchPreviewStyle.values)
              PrismChip(
                label: n.label,
                selected: state.notchStyle == n,
                dense: true,
                darkSurface: widget.darkSurface,
                onTap: () => state.setNotchStyle(n),
              ),
          ],
        ),
        if (widget.showOsNotice) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: widget.darkSurface
                  ? Colors.white.withValues(alpha: 0.08)
                  : theme.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.darkSurface
                    ? Colors.white.withValues(alpha: 0.14)
                    : theme.border,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: widget.darkSurface
                      ? Colors.white.withValues(alpha: 0.72)
                      : theme.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'System clock fonts, widgets, and notch shapes are drawn by Android/iOS OS — PrismWall previews them live so you can frame and export the wallpaper underneath with perfect legibility.',
                    style: TextStyle(
                      color: widget.darkSurface
                          ? Colors.white.withValues(alpha: 0.72)
                          : theme.textSecondary,
                      fontSize: 11.2,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
