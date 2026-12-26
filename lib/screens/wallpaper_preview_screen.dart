import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';
import '../services/gallery_picker_service.dart';
import '../services/wallpaper_platform_service.dart';
import '../services/wallpaper_renderer.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/lock_home_overlay.dart';
import '../widgets/wallpaper_artwork.dart';

class WallpaperPreviewScreen extends StatefulWidget {
  const WallpaperPreviewScreen({
    super.key,
    required this.item,
    this.heroTag,
  });

  final WallpaperItem item;
  final Object? heroTag;

  @override
  State<WallpaperPreviewScreen> createState() => _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState extends State<WallpaperPreviewScreen> {
  final GlobalKey _artKey = GlobalKey();
  PreviewMode _mode = PreviewMode.lockScreen;
  double _blur = 0;
  double _dim = 0;
  bool _showAdjust = false;
  bool _saving = false;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppStateScope.of(context).recordRecent(widget.item.id);
      }
    });
  }

  bool get _useDarkInk => widget.item.isLightTop && _dim < 0.28;

  Future<void> _handleSave() async {
    if (_saving) return;
    setState(() => _saving = true);
    final state = AppStateScope.of(context);
    if (!state.isFavorite(widget.item.id)) {
      state.toggleFavorite(widget.item.id);
    }
    final bytes = await WallpaperRenderer.renderItemBytes(
      widget.item,
      extraBlur: _blur,
      extraDim: _dim,
      boundaryKey: _artKey,
    );
    final result = await WallpaperPlatformService.saveWallpaper(
      item: widget.item,
      renderedBytes: bytes,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  void _openApplySheet() {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Apply Wallpaper',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose where to apply "${widget.item.title}"',
                    style: TextStyle(color: theme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  // iOS-style Pair Mode toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: theme.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.blur_on_rounded, color: theme.accent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Blur Home Pair (iOS Style)',
                                style: TextStyle(
                                  color: theme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Sharp on Lock, soft blurred & dimmed on Home',
                                style: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: state.pairBlurHome,
                          activeThumbColor: theme.accent,
                          onChanged: (val) {
                            state.setPairBlurHome(val);
                            setSheetState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final target in WallpaperTarget.values) ...[
                    _ApplyOptionTile(
                      title: target.label,
                      subtitle: switch (target) {
                        WallpaperTarget.home => 'Sets directly behind your app icons',
                        WallpaperTarget.lock => 'Sets directly on your lock screen',
                        WallpaperTarget.both => state.pairBlurHome
                            ? 'Sharp Lock Screen + softly blurred Home pair'
                            : 'Unified artwork across both screens',
                      },
                      icon: switch (target) {
                        WallpaperTarget.home => Icons.grid_view_rounded,
                        WallpaperTarget.lock => Icons.lock_outline_rounded,
                        WallpaperTarget.both => Icons.smartphone_rounded,
                      },
                      theme: theme,
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        if (_applying) return;
                        setState(() => _applying = true);
                        state.setActiveWallpaper(widget.item.id);
                        final lockBytes = await WallpaperRenderer.renderItemBytes(
                          widget.item,
                          extraBlur: _blur,
                          extraDim: _dim,
                          boundaryKey: _artKey,
                        );
                        Uint8List? pairedHomeBytes;
                        if (target == WallpaperTarget.both && state.pairBlurHome) {
                          pairedHomeBytes = await WallpaperRenderer.renderItemBytes(
                            widget.item,
                            extraBlur: _blur + 12,
                            extraDim: (_dim + 0.18).clamp(0.0, 0.65),
                          );
                        }
                        final result = await WallpaperPlatformService.applyWallpaper(
                          item: widget.item,
                          target: target,
                          renderedBytes: lockBytes,
                          pairedHomeBytes: pairedHomeBytes,
                        );
                        if (!mounted) return;
                        setState(() => _applying = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(result.message)),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openInfoSheet() {
    final theme = AppStateScope.of(context).designTheme;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.item.category.label.toUpperCase(),
                  style: TextStyle(
                    color: theme.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.item.title,
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.item.description,
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _MetaStat(label: 'Artist', value: widget.item.artist, theme: theme),
                    const SizedBox(width: 12),
                    _MetaStat(label: 'Resolution', value: widget.item.resolution, theme: theme),
                    const SizedBox(width: 12),
                    _MetaStat(label: 'Ratio', value: '9:16', theme: theme),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Palette (tap to copy hex)',
                  style: TextStyle(
                    color: theme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final c in widget.item.palette) ...[
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            final hex =
                                '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
                            Clipboard.setData(ClipboardData(text: hex));
                            Navigator.of(ctx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Copied $hex')),
                            );
                          },
                          child: Column(
                            children: [
                              Container(
                                height: 42,
                                decoration: BoxDecoration(
                                  color: c,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: theme.border),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                                style: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (c != widget.item.palette.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final isFav = state.isFavorite(widget.item.id);
    final topBarInk = _useDarkInk ? const Color(0xFF1A1917) : Colors.white;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            key: _artKey,
            child: widget.heroTag != null
                ? Hero(
                    tag: widget.heroTag!,
                    child: WallpaperArtwork(
                      item: widget.item,
                      blurSigma: _blur,
                      dimOpacity: _dim,
                    ),
                  )
                : WallpaperArtwork(
                    item: widget.item,
                    blurSigma: _blur,
                    dimOpacity: _dim,
                  ),
          ),
          // Lock or Home screen mockup overlay
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: switch (_mode) {
              PreviewMode.clean => const SizedBox.shrink(key: ValueKey('clean')),
              PreviewMode.lockScreen => LockScreenOverlay(
                  key: const ValueKey('lock'),
                  clockStyle: state.clockStyle,
                  useDarkInk: _useDarkInk,
                  widgetRow: state.lockWidgetRow,
                  notchStyle: state.notchStyle,
                  clockTint: state.clockTint,
                ),
              PreviewMode.homeScreen => HomeScreenOverlay(
                  key: const ValueKey('home'),
                  useDarkInk: _useDarkInk,
                ),
            },
          ),
          // Top floating action row
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    _GlassIconButton(
                      icon: Icons.arrow_back_rounded,
                      color: topBarInk,
                      useDarkBackdrop: !_useDarkInk,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    if (widget.item.isUserPhoto) ...[
                      _GlassIconButton(
                        icon: Icons.edit_rounded,
                        color: topBarInk,
                        useDarkBackdrop: !_useDarkInk,
                        onTap: () => GalleryPickerService.editExisting(context, widget.item),
                      ),
                      const SizedBox(width: 8),
                    ],
                    _GlassIconButton(
                      icon: Icons.info_outline_rounded,
                      color: topBarInk,
                      useDarkBackdrop: !_useDarkInk,
                      onTap: _openInfoSheet,
                    ),
                    const SizedBox(width: 8),
                    _GlassIconButton(
                      icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFav ? const Color(0xFFFF7A6B) : topBarInk,
                      useDarkBackdrop: !_useDarkInk,
                      onTap: () => state.toggleFavorite(widget.item.id),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bottom control deck
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_showAdjust) ...[
                      _AdjustPanel(
                        blur: _blur,
                        dim: _dim,
                        clockStyle: state.clockStyle,
                        accent: theme.accent,
                        onBlurChanged: (v) => setState(() => _blur = v),
                        onDimChanged: (v) => setState(() => _dim = v),
                        onClockStyleChanged: state.setClockStyle,
                      ),
                      const SizedBox(height: 10),
                    ],
                    // Mode switcher pill
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.44),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final mode in PreviewMode.values)
                                GestureDetector(
                                  onTap: () => setState(() => _mode = mode),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _mode == mode
                                          ? Colors.white
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      mode.label,
                                      style: TextStyle(
                                        color: _mode == mode
                                            ? const Color(0xFF141518)
                                            : Colors.white.withValues(alpha: 0.85),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Main bottom CTA bar
                    Row(
                      children: [
                        _BottomCircleAction(
                          icon: _showAdjust ? Icons.close_rounded : Icons.tune_rounded,
                          label: 'Tune',
                          active: _showAdjust,
                          accent: theme.accent,
                          onTap: () => setState(() => _showAdjust = !_showAdjust),
                        ),
                        const SizedBox(width: 10),
                        _BottomCircleAction(
                          icon: _saving
                              ? Icons.hourglass_top_rounded
                              : Icons.download_rounded,
                          label: 'Save',
                          active: false,
                          accent: theme.accent,
                          onTap: _handleSave,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: _openApplySheet,
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: theme.accent,
                                borderRadius: BorderRadius.circular(26),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _applying ? 'Applying...' : 'Set Wallpaper',
                                style: TextStyle(
                                  color: theme.accentForeground,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdjustPanel extends StatelessWidget {
  const _AdjustPanel({
    required this.blur,
    required this.dim,
    required this.clockStyle,
    required this.accent,
    required this.onBlurChanged,
    required this.onDimChanged,
    required this.onClockStyleChanged,
  });

  final double blur;
  final double dim;
  final ClockStyle clockStyle;
  final Color accent;
  final ValueChanged<double> onBlurChanged;
  final ValueChanged<double> onDimChanged;
  final ValueChanged<ClockStyle> onClockStyleChanged;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Depth Blur',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${blur.round()} px',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: accent,
                  thumbColor: accent,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                  overlayColor: accent.withValues(alpha: 0.15),
                ),
                child: Slider(
                  value: blur,
                  max: 24,
                  onChanged: onBlurChanged,
                ),
              ),
              Row(
                children: [
                  const Text(
                    'OLED Dim',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(dim * 100).round()}%',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: accent,
                  thumbColor: accent,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                  overlayColor: accent.withValues(alpha: 0.15),
                ),
                child: Slider(
                  value: dim,
                  max: 0.65,
                  onChanged: onDimChanged,
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final style in ClockStyle.values) ...[
                      GestureDetector(
                        onTap: () => onClockStyleChanged(style),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: clockStyle == style
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Text(
                            style.label,
                            style: TextStyle(
                              color: clockStyle == style
                                  ? const Color(0xFF141518)
                                  : Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final w in LockWidgetRow.values) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () => state.setLockWidgetRow(w),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: state.lockWidgetRow == w
                                ? accent
                                : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            w.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: state.lockWidgetRow == w
                                  ? const Color(0xFF141518)
                                  : Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (w != LockWidgetRow.values.last) const SizedBox(width: 5),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.color,
    required this.useDarkBackdrop,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final bool useDarkBackdrop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: useDarkBackdrop
                  ? Colors.black.withValues(alpha: 0.36)
                  : Colors.white.withValues(alpha: 0.48),
              border: Border.all(
                color: useDarkBackdrop
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.12),
              ),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}

class _BottomCircleAction extends StatelessWidget {
  const _BottomCircleAction({
    required this.icon,
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: active
                  ? accent.withValues(alpha: 0.24)
                  : Colors.black.withValues(alpha: 0.46),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: active
                    ? accent.withValues(alpha: 0.7)
                    : Colors.white.withValues(alpha: 0.18),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: active ? accent : Colors.white),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? accent : Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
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

class _ApplyOptionTile extends StatelessWidget {
  const _ApplyOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.theme,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final AppDesignTheme theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: theme.accent, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: theme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: theme.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _MetaStat extends StatelessWidget {
  const _MetaStat({
    required this.label,
    required this.value,
    required this.theme,
  });

  final String label;
  final String value;
  final AppDesignTheme theme;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: theme.textSecondary, fontSize: 10.5),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
