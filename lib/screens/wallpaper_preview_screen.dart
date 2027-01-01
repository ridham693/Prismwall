import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallpaper_catalog.dart';
import '../models/wallpaper_item.dart';
import '../services/gallery_picker_service.dart';
import '../services/wallpaper_platform_service.dart';
import '../services/wallpaper_renderer.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/common/prism_controls.dart';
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
  double _vignette = 0;
  double _warmth = 0;
  double _saturation = 1.0;
  double _tiltX = 0;
  double _tiltY = 0;
  Scene3DConfig? _scene3d;
  bool _showAdjust = false;
  int _adjustTab = 0; // 0 = Photo, 1 = Clock, 2 = 3D
  bool _saving = false;
  bool _sharing = false;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _scene3d = widget.item.scene3d;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppStateScope.of(context).recordRecent(widget.item.id);
      }
    });
  }

  bool get _useDarkInk => widget.item.isLightTop && _dim < 0.28 && !widget.item.is3D;

  PhotoEditSettings? _buildQuickEdits() {
    final base = widget.item.photoEdits;
    final hasQuick = _vignette > 0.01 || _warmth.abs() > 0.01 || (_saturation - 1.0).abs() > 0.01;
    if (!hasQuick) return base;
    return (base ?? const PhotoEditSettings()).copyWith(
      vignette: ((base?.vignette ?? 0) + _vignette).clamp(0.0, 0.85),
      warmth: ((base?.warmth ?? 0) + _warmth).clamp(-1.0, 1.0),
      saturation: ((base?.saturation ?? 1.0) * _saturation).clamp(0.0, 2.0),
    );
  }

  Future<void> _handleSave() async {
    if (_saving) return;
    setState(() => _saving = true);
    final state = AppStateScope.of(context);
    final bytes = await WallpaperRenderer.renderItemBytes(
      widget.item,
      extraBlur: _blur,
      extraDim: _dim,
      overrideEdits: _buildQuickEdits(),
      overrideScene3d: _scene3d,
      boundaryKey: _artKey,
    );
    final result = await WallpaperPlatformService.saveWallpaper(
      item: widget.item,
      renderedBytes: bytes,
    );
    state.recordDownload(widget.item.id);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  Future<void> _handleShare() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final bytes = await WallpaperRenderer.renderItemBytes(
      widget.item,
      extraBlur: _blur,
      extraDim: _dim,
      overrideEdits: _buildQuickEdits(),
      overrideScene3d: _scene3d,
      boundaryKey: _artKey,
    );
    final result = await WallpaperPlatformService.shareWallpaper(
      item: widget.item,
      renderedBytes: bytes,
    );
    if (!mounted) return;
    setState(() => _sharing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  void _openCollectionSheet() {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _AddToCollectionSheet(
        state: state,
        theme: theme,
        itemId: widget.item.id,
      ),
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
                          overrideEdits: _buildQuickEdits(),
                          overrideScene3d: _scene3d,
                          boundaryKey: _artKey,
                        );
                        Uint8List? pairedHomeBytes;
                        if (target == WallpaperTarget.both && state.pairBlurHome) {
                          pairedHomeBytes = await WallpaperRenderer.renderItemBytes(
                            widget.item,
                            extraBlur: _blur + 12,
                            extraDim: (_dim + 0.18).clamp(0.0, 0.65),
                            overrideEdits: _buildQuickEdits(),
                            overrideScene3d: _scene3d,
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
    final quickEdits = _buildQuickEdits();

    Widget artwork = WallpaperArtwork(
      item: widget.item,
      blurSigma: _blur,
      dimOpacity: _dim,
      overrideEdits: quickEdits,
      overrideScene3d: _scene3d,
      animate3d: _scene3d != null,
      interactive3d: _scene3d != null,
      on3dAngleChanged: (rx, ry) {
        if (_scene3d == null) return;
        setState(() {
          _scene3d = _scene3d!.copyWith(rotX: rx, rotY: ry, autoOrbit: false);
        });
      },
    );

    if (widget.heroTag != null && _scene3d == null) {
      artwork = Hero(tag: widget.heroTag!, child: artwork);
    }

    final parallaxActive = state.parallaxEnabled && _scene3d == null;

    Widget canvasLayer = RepaintBoundary(
      key: _artKey,
      child: artwork,
    );

    if (parallaxActive) {
      canvasLayer = GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanUpdate: (d) {
          setState(() {
            _tiltY = (_tiltY + d.delta.dx * 0.0022).clamp(-0.18, 0.18);
            _tiltX = (_tiltX - d.delta.dy * 0.0022).clamp(-0.18, 0.18);
          });
        },
        onPanEnd: (_) => setState(() {
          _tiltX = 0;
          _tiltY = 0;
        }),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(_tiltX)
            ..rotateY(_tiltY)
            ..scaleByDouble(1.06, 1.06, 1, 1),
          child: canvasLayer,
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          canvasLayer,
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
                  clockFont: state.clockFont,
                  clockTimeMode: state.clockTimeMode,
                  customClockTime: state.customClockTime,
                  use24Hour: state.use24HourClock,
                  showSeconds: state.showClockSeconds,
                  clockScale: state.clockScale,
                  clockOpacity: state.clockOpacity,
                  clockAlign: state.clockAlign,
                  dateFormat: state.clockDateFormat,
                  customBanner: state.customClockBanner,
                  clockEffect: state.clockEffect,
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    _GlassIconButton(
                      icon: Icons.arrow_back_rounded,
                      color: topBarInk,
                      useDarkBackdrop: !_useDarkInk,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    if (_scene3d != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.view_in_ar_rounded, size: 13, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'Spin',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (widget.item.isUserPhoto) ...[
                      _GlassIconButton(
                        icon: Icons.edit_rounded,
                        color: topBarInk,
                        useDarkBackdrop: !_useDarkInk,
                        onTap: () => GalleryPickerService.editExisting(context, widget.item),
                      ),
                      const SizedBox(width: 6),
                    ],
                    _GlassIconButton(
                      icon: Icons.collections_bookmark_outlined,
                      color: topBarInk,
                      useDarkBackdrop: !_useDarkInk,
                      onTap: _openCollectionSheet,
                    ),
                    const SizedBox(width: 6),
                    _GlassIconButton(
                      icon: _sharing ? Icons.hourglass_top_rounded : Icons.share_rounded,
                      color: topBarInk,
                      useDarkBackdrop: !_useDarkInk,
                      onTap: _handleShare,
                    ),
                    const SizedBox(width: 6),
                    _GlassIconButton(
                      icon: Icons.info_outline_rounded,
                      color: topBarInk,
                      useDarkBackdrop: !_useDarkInk,
                      onTap: _openInfoSheet,
                    ),
                    const SizedBox(width: 6),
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
                        activeTab: _adjustTab,
                        onTabChanged: (t) => setState(() => _adjustTab = t),
                        blur: _blur,
                        dim: _dim,
                        vignette: _vignette,
                        warmth: _warmth,
                        saturation: _saturation,
                        scene3d: _scene3d,
                        accent: theme.accent,
                        onBlurChanged: (v) => setState(() => _blur = v),
                        onDimChanged: (v) => setState(() => _dim = v),
                        onVignetteChanged: (v) => setState(() => _vignette = v),
                        onWarmthChanged: (v) => setState(() => _warmth = v),
                        onSaturationChanged: (v) => setState(() => _saturation = v),
                        onResetPhoto: () => setState(() {
                          _blur = 0;
                          _dim = 0;
                          _vignette = 0;
                          _warmth = 0;
                          _saturation = 1.0;
                        }),
                        onScene3dChanged: (s) => setState(() => _scene3d = s),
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
    required this.activeTab,
    required this.onTabChanged,
    required this.blur,
    required this.dim,
    required this.vignette,
    required this.warmth,
    required this.saturation,
    required this.scene3d,
    required this.accent,
    required this.onBlurChanged,
    required this.onDimChanged,
    required this.onVignetteChanged,
    required this.onWarmthChanged,
    required this.onSaturationChanged,
    required this.onResetPhoto,
    required this.onScene3dChanged,
  });

  final int activeTab;
  final ValueChanged<int> onTabChanged;
  final double blur;
  final double dim;
  final double vignette;
  final double warmth;
  final double saturation;
  final Scene3DConfig? scene3d;
  final Color accent;
  final ValueChanged<double> onBlurChanged;
  final ValueChanged<double> onDimChanged;
  final ValueChanged<double> onVignetteChanged;
  final ValueChanged<double> onWarmthChanged;
  final ValueChanged<double> onSaturationChanged;
  final VoidCallback onResetPhoto;
  final ValueChanged<Scene3DConfig> onScene3dChanged;

  Widget _sliderRow(
    BuildContext context,
    String label,
    String valueLabel,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              valueLabel,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 11,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 28,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: accent,
              thumbColor: accent,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
              overlayColor: accent.withValues(alpha: 0.15),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              trackHeight: 2.8,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _chipPill(String label, bool selected, VoidCallback onTap, {bool useAccent = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: selected
              ? (useAccent ? accent : Colors.white)
              : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF141518) : Colors.white,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final tabs = ['Photo', 'Clock', '3D'];

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 265),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tab strip
              Row(
                children: [
                  for (var i = 0; i < tabs.length; i++) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onTabChanged(i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: activeTab == i
                                ? accent
                                : Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            tabs[i],
                            style: TextStyle(
                              color: activeTab == i
                                  ? const Color(0xFF141518)
                                  : Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (i < tabs.length - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  child: switch (activeTab) {
                    0 => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sliderRow(context, 'Depth Blur', '${blur.round()} px', blur, 0, 24, onBlurChanged),
                          _sliderRow(context, 'OLED Dim', '${(dim * 100).round()}%', dim, 0, 0.65, onDimChanged),
                          _sliderRow(context, 'Vignette', '${(vignette * 100).round()}%', vignette, 0, 0.8, onVignetteChanged),
                          _sliderRow(context, 'Warmth', '${(warmth * 100).round()}', warmth, -0.8, 0.8, onWarmthChanged),
                          _sliderRow(context, 'Color Boost', '${(saturation * 100).round()}%', saturation, 0.2, 1.8, onSaturationChanged),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: onResetPhoto,
                              child: Text(
                                'Reset Photo Adjustments',
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    1 => const ClockSettingsPanel(darkSurface: true),
                    _ => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (scene3d == null) ...[
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    '3D Parallax Touch Tilt',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Switch(
                                  value: state.parallaxEnabled,
                                  activeThumbColor: accent,
                                  onChanged: state.setParallaxEnabled,
                                ),
                              ],
                            ),
                            Text(
                              'Drag anywhere on the wallpaper to tilt in 3D perspective. Open any wallpaper marked "3D" or use 3D Studio to customize real 3D scenes.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                            ),
                          ] else ...[
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final type in Scene3DType.values)
                                    _chipPill(
                                      type.label,
                                      scene3d!.type == type,
                                      () => onScene3dChanged(scene3d!.copyWith(type: type)),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 7),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final m in Scene3DRenderMode.values)
                                    _chipPill(
                                      m.label,
                                      scene3d!.renderMode == m,
                                      () => onScene3dChanged(scene3d!.copyWith(renderMode: m)),
                                      useAccent: true,
                                    ),
                                  _chipPill(
                                    scene3d!.autoOrbit ? 'Auto Spin: ON' : 'Auto Spin: OFF',
                                    scene3d!.autoOrbit,
                                    () => onScene3dChanged(scene3d!.copyWith(autoOrbit: !scene3d!.autoOrbit)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            _sliderRow(
                              context,
                              'Zoom',
                              '${(scene3d!.zoom * 100).round()}%',
                              scene3d!.zoom,
                              0.65,
                              1.55,
                              (v) => onScene3dChanged(scene3d!.copyWith(zoom: v)),
                            ),
                            _sliderRow(
                              context,
                              'Glow',
                              '${(scene3d!.glow * 100).round()}%',
                              scene3d!.glow,
                              0.0,
                              1.0,
                              (v) => onScene3dChanged(scene3d!.copyWith(glow: v)),
                            ),
                            _sliderRow(
                              context,
                              'Stars',
                              '${(scene3d!.starDensity * 100).round()}%',
                              scene3d!.starDensity,
                              0.0,
                              1.0,
                              (v) => onScene3dChanged(scene3d!.copyWith(starDensity: v)),
                            ),
                            const SizedBox(height: 4),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final (_, pal) in WallpaperCatalog.scene3dPalettes)
                                    GestureDetector(
                                      onTap: () => onScene3dChanged(scene3d!.copyWith(colors: pal)),
                                      child: Container(
                                        width: 26,
                                        height: 26,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(colors: [pal[1], pal[2]]),
                                          border: Border.all(
                                            color: scene3d!.colors == pal ? Colors.white : Colors.white24,
                                            width: scene3d!.colors == pal ? 2.4 : 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                  },
                ),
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

class _AddToCollectionSheet extends StatefulWidget {
  const _AddToCollectionSheet({
    required this.state,
    required this.theme,
    required this.itemId,
  });

  final AppState state;
  final AppDesignTheme theme;
  final String itemId;

  @override
  State<_AddToCollectionSheet> createState() => _AddToCollectionSheetState();
}

class _AddToCollectionSheetState extends State<_AddToCollectionSheet> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final theme = widget.theme;
    return ListenableBuilder(
      listenable: state,
      builder: (ctx, _) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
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
              const SizedBox(height: 16),
              Text(
                'Add to Collection',
                style: TextStyle(
                  color: theme.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      style: TextStyle(color: theme.textPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Create new collection...',
                        hintStyle: TextStyle(
                          color: theme.textSecondary,
                          fontSize: 13,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: theme.surfaceElevated,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: theme.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      final name = _nameController.text.trim();
                      if (name.isEmpty) return;
                      state.createCollection(
                        name,
                        initialIds: [widget.itemId],
                      );
                      _nameController.clear();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.accent,
                      foregroundColor: theme.accentForeground,
                    ),
                    child: const Text('Create'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.collections.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'No collections yet — create one above.',
                    style: TextStyle(color: theme.textSecondary, fontSize: 12.5),
                  ),
                )
              else
                for (final col in state.collections)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      col.wallpaperIds.contains(widget.itemId)
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: col.wallpaperIds.contains(widget.itemId)
                          ? theme.accent
                          : theme.textSecondary,
                    ),
                    title: Text(
                      col.name,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${col.wallpaperIds.length} wallpapers',
                      style: TextStyle(color: theme.textSecondary, fontSize: 12),
                    ),
                    onTap: () =>
                        state.toggleItemInCollection(col.id, widget.itemId),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
