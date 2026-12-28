import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/wallpaper_catalog.dart';
import '../models/wallpaper_item.dart';
import '../services/gallery_picker_service.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/lock_home_overlay.dart';
import '../widgets/wallpaper_artwork.dart';
import 'wallpaper_preview_screen.dart';

class StudioScreen extends StatefulWidget {
  const StudioScreen({super.key});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  ProceduralPattern _pattern = ProceduralPattern.meshAura;
  int _paletteIndex = 0;
  int _seed = 42;
  double _grain = 0.14;
  Scene3DType _scene3dType = Scene3DType.crystalPoly;
  Scene3DRenderMode _scene3dMode = Scene3DRenderMode.shaded;
  int _scene3dPaletteIdx = 0;
  double _scene3dRotX = 0.35;
  double _scene3dRotY = 0.55;
  double _scene3dZoom = 1.0;
  double _scene3dGlow = 0.72;
  bool _scene3dAutoOrbit = false;
  final TextEditingController _bannerController = TextEditingController();
  final math.Random _rng = math.Random();

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  WallpaperItem _buildDraft3dWallpaper() {
    final (palName, colors) = WallpaperCatalog.scene3dPalettes[_scene3dPaletteIdx];
    return WallpaperItem(
      id: 'draft_3d_${_scene3dType.name}_${_scene3dMode.name}_$_scene3dPaletteIdx',
      title: '3D ${_scene3dType.label} · $palName',
      subtitle: 'Custom 3D · ${_scene3dMode.label}',
      category: WallpaperCategory.abstract3d,
      tones: const [ColorTone.dark, ColorTone.cool],
      palette: colors,
      setId: 'set_3d_spatial',
      isLightTop: false,
      description:
          'Interactive perspective-projected 3D ${_scene3dType.label.toLowerCase()} wallpaper crafted in PrismWall 3D Studio.',
      scene3d: Scene3DConfig(
        type: _scene3dType,
        colors: colors,
        renderMode: _scene3dMode,
        rotX: _scene3dRotX,
        rotY: _scene3dRotY,
        zoom: _scene3dZoom,
        glow: _scene3dGlow,
        autoOrbit: _scene3dAutoOrbit,
      ),
      artist: 'You · 3D Studio',
      resolution: '1080 × 1920',
    );
  }

  WallpaperItem _buildDraftWallpaper() {
    final colors = WallpaperCatalog.studioPalettes[_paletteIndex];
    final isLightTop = colors.first.computeLuminance() > 0.52;
    return WallpaperItem(
      id: 'custom_${_pattern.name}_${_paletteIndex}_$_seed',
      title: '${_pattern.label} #$_seed',
      subtitle: 'Studio generated design',
      category: _pattern == ProceduralPattern.minimalArch
          ? WallpaperCategory.minimalist
          : WallpaperCategory.abstract3d,
      tones: isLightTop ? const [ColorTone.neutral] : const [ColorTone.dark],
      palette: colors,
      setId: 'custom',
      isLightTop: isLightTop,
      description:
          'Custom ${_pattern.label.toLowerCase()} artwork generated inside PrismWall Studio with seed $_seed.',
      procedural: ProceduralWallpaperConfig(
        pattern: _pattern,
        colors: colors,
        seed: _seed,
        grain: _grain,
      ),
      artist: 'You · Studio',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final draft = _buildDraftWallpaper();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Design Studio',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Switch app themes, layout style, or craft custom wallpapers',
                    style: TextStyle(color: theme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Prominent Gallery Photo Import card
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
            child: GestureDetector(
              onTap: () => GalleryPickerService.pickAndEdit(context),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.surface,
                  borderRadius: BorderRadius.circular(state.cornerStyle.cardRadius),
                  border: Border.all(color: theme.accent.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: theme.accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_rounded,
                        color: theme.accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add Photo from Gallery',
                            style: TextStyle(
                              color: theme.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Crop, grade, blur, vignette, frame & preview',
                            style: TextStyle(
                              color: theme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: theme.accent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        'Import',
                        style: TextStyle(
                          color: theme.accentForeground,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Section 1: App Design Themes
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text(
              'APP DESIGN THEME',
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 124,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: AppDesignTheme.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final candidate = AppDesignTheme.all[index];
                final selected = candidate.id == state.designId;
                return GestureDetector(
                  onTap: () => state.setDesignTheme(candidate.id, adoptDefaultCorners: true),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 146,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: candidate.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? theme.accent : theme.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            for (final c in candidate.swatch)
                              Container(
                                width: 16,
                                height: 16,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: candidate.isDark
                                        ? Colors.white.withValues(alpha: 0.25)
                                        : Colors.black.withValues(alpha: 0.14),
                                  ),
                                ),
                              ),
                            const Spacer(),
                            if (selected)
                              Icon(Icons.check_circle_rounded, color: candidate.accent, size: 17),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          candidate.name,
                          style: TextStyle(
                            color: candidate.textPrimary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          candidate.tagline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: candidate.textSecondary,
                            fontSize: 10.5,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        // Section 2: Interface Preferences
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            child: Text(
              'INTERFACE & CLOCK STYLE',
              style: TextStyle(
                color: theme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(state.cornerStyle.cardRadius),
                border: Border.all(color: theme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Corner Geometry',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final c in CornerStyle.values) ...[
                        Expanded(
                          child: _ChoicePill(
                            label: c.label,
                            selected: state.cornerStyle == c,
                            theme: theme,
                            onTap: () => state.setCornerStyle(c),
                          ),
                        ),
                        if (c != CornerStyle.values.last) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Grid Layout',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final g in GridDensity.values) ...[
                        Expanded(
                          child: _ChoicePill(
                            label: g.label,
                            selected: state.gridDensity == g,
                            theme: theme,
                            onTap: () => state.setGridDensity(g),
                          ),
                        ),
                        if (g != GridDensity.values.last) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Lock Clock Typography (iOS & Custom)',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final k in ClockStyle.values) ...[
                          SizedBox(
                            width: 78,
                            child: _ChoicePill(
                              label: k.label,
                              selected: state.clockStyle == k,
                              theme: theme,
                              onTap: () => state.setClockStyle(k),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Lock Screen Widgets',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final w in LockWidgetRow.values) ...[
                        Expanded(
                          child: _ChoicePill(
                            label: w.label,
                            selected: state.lockWidgetRow == w,
                            theme: theme,
                            onTap: () => state.setLockWidgetRow(w),
                          ),
                        ),
                        if (w != LockWidgetRow.values.last) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Device Preview Style',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final n in NotchPreviewStyle.values) ...[
                        Expanded(
                          child: _ChoicePill(
                            label: n.label,
                            selected: state.notchStyle == n,
                            theme: theme,
                            onTap: () => state.setNotchStyle(n),
                          ),
                        ),
                        if (n != NotchPreviewStyle.values.last) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Clock Tint',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => state.setClockTint(null),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: state.clockTint == null
                                  ? theme.accent
                                  : theme.surfaceElevated,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Auto',
                              style: TextStyle(
                                color: state.clockTint == null
                                    ? theme.accentForeground
                                    : theme.textPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        for (final col in const [
                          Colors.white,
                          Color(0xFF1A1917),
                          Color(0xFFE2C391),
                          Color(0xFFB85D43),
                          Color(0xFF95C5AE),
                          Color(0xFF4FD1C5),
                        ])
                          GestureDetector(
                            onTap: () => state.setClockTint(col),
                            child: Container(
                              width: 26,
                              height: 26,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: col,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: state.clockTint == col
                                      ? theme.accent
                                      : theme.border,
                                  width: state.clockTint == col ? 2.5 : 1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Clock Font',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in ClockFontFamily.values) ...[
                          SizedBox(
                            width: 78,
                            child: _ChoicePill(
                              label: f.label,
                              selected: state.clockFont == f,
                              theme: theme,
                              onTap: () => state.setClockFont(f),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Clock Time & Format',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final mode in ClockTimeMode.values) ...[
                          SizedBox(
                            width: 74,
                            child: _ChoicePill(
                              label: mode == ClockTimeMode.custom
                                  ? '${state.customClockTime.hour.toString().padLeft(2, '0')}:${state.customClockTime.minute.toString().padLeft(2, '0')}'
                                  : mode.label,
                              selected: state.clockTimeMode == mode,
                              theme: theme,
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
                          ),
                          const SizedBox(width: 6),
                        ],
                        SizedBox(
                          width: 58,
                          child: _ChoicePill(
                            label: '24h',
                            selected: state.use24HourClock,
                            theme: theme,
                            onTap: () => state.setUse24HourClock(!state.use24HourClock),
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 58,
                          child: _ChoicePill(
                            label: 'Sec',
                            selected: state.showClockSeconds,
                            theme: theme,
                            onTap: () => state.setShowClockSeconds(!state.showClockSeconds),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Clock Effect & Alignment',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final e in ClockEffect.values) ...[
                          SizedBox(
                            width: 70,
                            child: _ChoicePill(
                              label: e.label,
                              selected: state.clockEffect == e,
                              theme: theme,
                              onTap: () => state.setClockEffect(e),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        for (final a in ClockAlign.values) ...[
                          SizedBox(
                            width: 66,
                            child: _ChoicePill(
                              label: a.label,
                              selected: state.clockAlign == a,
                              theme: theme,
                              onTap: () => state.setClockAlign(a),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Date & Custom Banner',
                    style: TextStyle(
                      color: theme.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final df in ClockDateFormat.values) ...[
                        Expanded(
                          child: _ChoicePill(
                            label: df.label,
                            selected: state.clockDateFormat == df,
                            theme: theme,
                            onTap: () => state.setClockDateFormat(df),
                          ),
                        ),
                        if (df != ClockDateFormat.values.last) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                  if (state.clockDateFormat == ClockDateFormat.customText) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _bannerController,
                      onChanged: state.setCustomClockBanner,
                      style: TextStyle(color: theme.textPrimary, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Type custom front greeting or name...',
                        hintStyle: TextStyle(color: theme.textSecondary, fontSize: 12.5),
                        filled: true,
                        fillColor: theme.surfaceElevated,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: theme.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: theme.border),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Clock Size',
                        style: TextStyle(
                          color: theme.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(state.clockScale * 100).round()}%',
                        style: TextStyle(color: theme.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: theme.accent,
                      thumbColor: theme.accent,
                      inactiveTrackColor: theme.surfaceElevated,
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: state.clockScale,
                      min: 0.7,
                      max: 1.35,
                      onChanged: state.setClockScale,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '3D Touch Parallax Tilt',
                          style: TextStyle(
                            color: theme.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Switch(
                        value: state.parallaxEnabled,
                        activeThumbColor: theme.accent,
                        onChanged: state.setParallaxEnabled,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // Section 3: Procedural Wallpaper Creator
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'WALLPAPER GENERATOR',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _seed = _rng.nextInt(9999)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shuffle_rounded, size: 15, color: theme.accent),
                      const SizedBox(width: 4),
                      Text(
                        'Shuffle',
                        style: TextStyle(
                          color: theme.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(state.cornerStyle.cardRadius),
                border: Border.all(color: theme.border),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Live phone preview thumbnail
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => WallpaperPreviewScreen(item: draft),
                          ),
                        ),
                        child: Container(
                          width: 126,
                          height: 222,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: theme.textPrimary.withValues(alpha: 0.2),
                              width: 2.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                WallpaperArtwork(item: draft),
                                LockScreenOverlay(
                                  clockStyle: state.clockStyle,
                                  useDarkInk: draft.isLightTop,
                                  compact: true,
                                  clockFont: state.clockFont,
                                  clockTimeMode: state.clockTimeMode,
                                  customClockTime: state.customClockTime,
                                  use24Hour: state.use24HourClock,
                                  clockAlign: state.clockAlign,
                                  clockTint: state.clockTint,
                                  dateFormat: state.clockDateFormat,
                                  customBanner: state.customClockBanner,
                                  clockEffect: state.clockEffect,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Controls column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pattern',
                              style: TextStyle(
                                color: theme.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final p in ProceduralPattern.values)
                                  GestureDetector(
                                    onTap: () => setState(() => _pattern = p),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _pattern == p
                                            ? theme.accent
                                            : theme.surfaceElevated,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        p.label,
                                        style: TextStyle(
                                          color: _pattern == p
                                              ? theme.accentForeground
                                              : theme.textPrimary,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Palette',
                              style: TextStyle(
                                color: theme.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (var i = 0; i < WallpaperCatalog.studioPalettes.length; i++)
                                  GestureDetector(
                                    onTap: () => setState(() => _paletteIndex = i),
                                    child: Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: WallpaperCatalog.studioPalettes[i].take(3).toList(),
                                        ),
                                        border: Border.all(
                                          color: _paletteIndex == i
                                              ? theme.accent
                                              : theme.border,
                                          width: _paletteIndex == i ? 2.5 : 1,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Text(
                                  'Film Grain',
                                  style: TextStyle(
                                    color: theme.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${(_grain * 100).round()}%',
                                  style: TextStyle(color: theme.textSecondary, fontSize: 11),
                                ),
                              ],
                            ),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: theme.accent,
                                thumbColor: theme.accent,
                                inactiveTrackColor: theme.surfaceElevated,
                                trackHeight: 3,
                              ),
                              child: Slider(
                                value: _grain,
                                max: 0.4,
                                onChanged: (v) => setState(() => _grain = v),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WallpaperPreviewScreen(item: draft),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.textPrimary,
                            side: BorderSide(color: theme.border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: const Text(
                            'Full Preview',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final saved = WallpaperItem(
                              id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
                              title: '${_pattern.label} #$_seed',
                              subtitle: 'Custom Studio design',
                              category: draft.category,
                              tones: draft.tones,
                              palette: draft.palette,
                              setId: 'custom',
                              isLightTop: draft.isLightTop,
                              description: draft.description,
                              procedural: draft.procedural,
                              artist: 'You · Studio',
                            );
                            state.addCustomWallpaper(saved);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Added "${saved.title}" to Saved & Explore'),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.accent,
                            foregroundColor: theme.accentForeground,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: const Text(
                            'Save Design',
                            style: TextStyle(fontWeight: FontWeight.w700),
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
        // Section 4: Interactive 3D Wallpaper Studio
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '3D WALLPAPER STUDIO',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _scene3dAutoOrbit = !_scene3dAutoOrbit),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _scene3dAutoOrbit
                            ? Icons.pause_circle_outline_rounded
                            : Icons.play_circle_outline_rounded,
                        size: 15,
                        color: theme.accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _scene3dAutoOrbit ? 'Spinning' : 'Auto Spin',
                        style: TextStyle(
                          color: theme.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Builder(
            builder: (context) {
              final draft3d = _buildDraft3dWallpaper();
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 114),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(state.cornerStyle.cardRadius),
                    border: Border.all(color: theme.accent.withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 126,
                            height: 222,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: theme.accent.withValues(alpha: 0.45),
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  WallpaperArtwork(
                                    item: draft3d,
                                    animate3d: _scene3dAutoOrbit,
                                    interactive3d: true,
                                    on3dAngleChanged: (rx, ry) {
                                      setState(() {
                                        _scene3dRotX = rx;
                                        _scene3dRotY = ry;
                                        _scene3dAutoOrbit = false;
                                      });
                                    },
                                  ),
                                  LockScreenOverlay(
                                    clockStyle: state.clockStyle,
                                    useDarkInk: false,
                                    compact: true,
                                    clockFont: state.clockFont,
                                    clockTimeMode: state.clockTimeMode,
                                    customClockTime: state.customClockTime,
                                    use24Hour: state.use24HourClock,
                                    clockAlign: state.clockAlign,
                                    clockTint: state.clockTint,
                                  ),
                                  Positioned(
                                    left: 6,
                                    right: 6,
                                    bottom: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.55),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Text(
                                        'Drag to spin 3D',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '3D Scene',
                                  style: TextStyle(
                                    color: theme.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final t in Scene3DType.values)
                                      GestureDetector(
                                        onTap: () => setState(() => _scene3dType = t),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 9,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _scene3dType == t
                                                ? theme.accent
                                                : theme.surfaceElevated,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            t.label,
                                            style: TextStyle(
                                              color: _scene3dType == t
                                                  ? theme.accentForeground
                                                  : theme.textPrimary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Render Style',
                                  style: TextStyle(
                                    color: theme.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    for (final m in Scene3DRenderMode.values) ...[
                                      Expanded(
                                        child: _ChoicePill(
                                          label: m.label,
                                          selected: _scene3dMode == m,
                                          theme: theme,
                                          onTap: () => setState(() => _scene3dMode = m),
                                        ),
                                      ),
                                      if (m != Scene3DRenderMode.values.last)
                                        const SizedBox(width: 5),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '3D Palette',
                                  style: TextStyle(
                                    color: theme.textSecondary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 7,
                                  runSpacing: 7,
                                  children: [
                                    for (var i = 0;
                                        i < WallpaperCatalog.scene3dPalettes.length;
                                        i++)
                                      GestureDetector(
                                        onTap: () => setState(() => _scene3dPaletteIdx = i),
                                        child: Container(
                                          width: 26,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: WallpaperCatalog
                                                  .scene3dPalettes[i].$2
                                                  .skip(1)
                                                  .take(2)
                                                  .toList(),
                                            ),
                                            border: Border.all(
                                              color: _scene3dPaletteIdx == i
                                                  ? theme.accent
                                                  : theme.border,
                                              width: _scene3dPaletteIdx == i ? 2.5 : 1,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Text(
                                      'Zoom',
                                      style: TextStyle(
                                        color: theme.textSecondary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${(_scene3dZoom * 100).round()}%',
                                      style: TextStyle(color: theme.textSecondary, fontSize: 10.5),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 26,
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: theme.accent,
                                      thumbColor: theme.accent,
                                      inactiveTrackColor: theme.surfaceElevated,
                                      trackHeight: 2.8,
                                    ),
                                    child: Slider(
                                      value: _scene3dZoom,
                                      min: 0.65,
                                      max: 1.5,
                                      onChanged: (v) => setState(() => _scene3dZoom = v),
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      'Glow',
                                      style: TextStyle(
                                        color: theme.textSecondary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${(_scene3dGlow * 100).round()}%',
                                      style: TextStyle(color: theme.textSecondary, fontSize: 10.5),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 26,
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: theme.accent,
                                      thumbColor: theme.accent,
                                      inactiveTrackColor: theme.surfaceElevated,
                                      trackHeight: 2.8,
                                    ),
                                    child: Slider(
                                      value: _scene3dGlow,
                                      onChanged: (v) => setState(() => _scene3dGlow = v),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => WallpaperPreviewScreen(item: draft3d),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.textPrimary,
                                side: BorderSide(color: theme.border),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                              child: const Text(
                                'Open 3D',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                final saved = WallpaperItem(
                                  id: 'custom3d_${DateTime.now().microsecondsSinceEpoch}',
                                  title: draft3d.title,
                                  subtitle: draft3d.subtitle,
                                  category: WallpaperCategory.abstract3d,
                                  tones: draft3d.tones,
                                  palette: draft3d.palette,
                                  setId: 'set_3d_spatial',
                                  isLightTop: false,
                                  description: draft3d.description,
                                  scene3d: draft3d.scene3d,
                                  artist: 'You · 3D Studio',
                                  resolution: '1080 × 1920',
                                );
                                state.addCustomWallpaper(saved);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Saved 3D "${saved.title}" to Saved & Explore'),
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: theme.accent,
                                foregroundColor: theme.accentForeground,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                              child: const Text(
                                'Save 3D',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AppDesignTheme theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? theme.accent : theme.surfaceElevated,
          borderRadius: BorderRadius.circular(11),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? theme.accentForeground : theme.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
