import 'dart:typed_data';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';
import '../services/wallpaper_platform_service.dart';
import '../services/wallpaper_renderer.dart';
import '../state/app_state.dart';
import '../theme/app_design_theme.dart';
import '../widgets/lock_home_overlay.dart';
import '../widgets/wallpaper_artwork.dart';

enum _EditorTab {
  presets,
  adjust,
  effects,
  text,
  frame,
}

extension _EditorTabX on _EditorTab {
  String get label => switch (this) {
        _EditorTab.presets => 'Presets',
        _EditorTab.adjust => 'Adjust',
        _EditorTab.effects => 'Effects',
        _EditorTab.text => 'Text',
        _EditorTab.frame => 'Frame',
      };
}

class PhotoEditorScreen extends StatefulWidget {
  const PhotoEditorScreen({
    super.key,
    required this.imageBytes,
    this.initialTitle = 'My Wallpaper',
    this.existingItem,
  });

  final Uint8List imageBytes;
  final String initialTitle;
  final WallpaperItem? existingItem;

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  static const List<Color> _washColors = [
    Color(0xFFD99455), // Amber
    Color(0xFF287C87), // Teal
    Color(0xFFBA6572), // Rose
    Color(0xFF3A6B57), // Pine
    Color(0xFF3C4F6B), // Slate
    Color(0xFF1F2329), // Charcoal
  ];

  static const List<Color> _frameColors = [
    Color(0xFFF7F4EE), // Ivory
    Color(0xFFFFFFFF), // Pure white
    Color(0xFF141517), // Charcoal
    Color(0xFFE6D5C0), // Sand
    Color(0xFF8AA395), // Sage
    Color(0xFFB85D43), // Terracotta
  ];

  static const List<Color> _captionColors = [
    Colors.white,
    Color(0xFF18181A),
    Color(0xFFE2C391),
    Color(0xFFB85D43),
    Color(0xFF95C5AE),
    Color(0xFF4FD1C5),
  ];

  late PhotoEditSettings _edits;
  final List<PhotoEditSettings> _undoStack = [];
  final List<PhotoEditSettings> _redoStack = [];
  late TextEditingController _titleController;
  late TextEditingController _captionController;
  _EditorTab _tab = _EditorTab.presets;
  PreviewMode _mode = PreviewMode.lockScreen;
  bool _compareOriginal = false;
  bool _exporting = false;
  double _baseScale = 1.0;

  @override
  void initState() {
    super.initState();
    _edits = widget.existingItem?.photoEdits ?? const PhotoEditSettings();
    _titleController = TextEditingController(
      text: widget.existingItem?.title ?? widget.initialTitle,
    );
    _captionController = TextEditingController(text: _edits.captionText);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _captionController.dispose();
    super.dispose();
  }

  void _commitHistorySnapshot() {
    _undoStack.add(_edits);
    if (_undoStack.length > 30) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    setState(() {
      _redoStack.add(_edits);
      _edits = _undoStack.removeLast();
      _captionController.text = _edits.captionText;
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() {
      _undoStack.add(_edits);
      _edits = _redoStack.removeLast();
      _captionController.text = _edits.captionText;
    });
  }

  WallpaperItem _buildDraft({String? id, String? localFileName}) {
    final title = _titleController.text.trim().isEmpty
        ? 'My Wallpaper'
        : _titleController.text.trim();
    return WallpaperItem(
      id: id ?? widget.existingItem?.id ?? 'photo_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      subtitle: '${_edits.preset.label} · Custom photo',
      category: WallpaperCategory.personal,
      tones: _edits.useDarkInk
          ? const [ColorTone.neutral]
          : const [ColorTone.dark],
      palette: const [
        Color(0xFF1F2329),
        Color(0xFF5D6A78),
        Color(0xFFC89179),
        Color(0xFFF3EFE8),
      ],
      setId: 'personal',
      isLightTop: _edits.useDarkInk,
      description:
          'Imported from gallery and customized with ${_edits.preset.label} grading in PrismWall.',
      imageBytes: widget.imageBytes,
      localFileName: localFileName ?? widget.existingItem?.localFileName,
      photoEdits: _edits,
      artist: 'Your Gallery',
      resolution: 'Custom 9:16',
    );
  }

  void _resetAll() {
    _commitHistorySnapshot();
    setState(() {
      _edits = const PhotoEditSettings();
      _captionController.clear();
      _compareOriginal = false;
    });
  }

  Future<void> _handleExportShare() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final state = AppStateScope.of(context);
    final draft = _buildDraft(id: 'export_preview');
    final bytes = await WallpaperRenderer.renderItemBytes(
      draft,
      overrideEdits: _edits,
    );
    final result = await WallpaperPlatformService.shareWallpaper(
      item: draft,
      renderedBytes: bytes,
    );
    if (widget.existingItem != null) {
      state.recordDownload(widget.existingItem!.id);
    }
    if (!mounted) return;
    setState(() => _exporting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  Future<void> _saveWithTitle() async {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: theme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            widget.existingItem != null ? 'Update Wallpaper' : 'Save Wallpaper',
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: TextField(
            controller: _titleController,
            autofocus: true,
            maxLength: 28,
            style: TextStyle(color: theme.textPrimary),
            decoration: InputDecoration(
              labelText: 'Wallpaper name',
              labelStyle: TextStyle(color: theme.textSecondary),
              filled: true,
              fillColor: theme.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: theme.border),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('Cancel', style: TextStyle(color: theme.textSecondary)),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: theme.accent,
                foregroundColor: theme.accentForeground,
              ),
              child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final id = widget.existingItem?.id ?? 'photo_${DateTime.now().microsecondsSinceEpoch}';
    final initialLocalFile = widget.existingItem?.localFileName;
    final saved = _buildDraft(id: id, localFileName: initialLocalFile);
    if (widget.existingItem != null) {
      state.updateCustomWallpaper(saved);
    } else {
      state.addCustomWallpaper(saved);
    }
    state.setActiveWallpaper(saved.id);
    if (initialLocalFile == null && WallpaperPlatformService.isAndroid) {
      WallpaperPlatformService.saveCustomFile(
        fileName: '$id.png',
        bytes: widget.imageBytes,
      ).then((localFile) {
        if (localFile != null) {
          state.updateCustomWallpaper(saved.copyWith(localFileName: localFile));
        }
      });
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved "${saved.title}" to My Photos & Saved'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = state.designTheme;
    final draft = _buildDraft(id: 'draft_preview');

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Interactive pan + pinch zoom canvas
          GestureDetector(
            onScaleStart: (_) {
              _commitHistorySnapshot();
              _baseScale = _edits.scale;
            },
            onScaleUpdate: (details) {
              setState(() {
                final nextScale = (_baseScale * details.scale).clamp(0.85, 3.2);
                _edits = _edits.copyWith(
                  scale: nextScale,
                  offsetX: (_edits.offsetX + details.focalPointDelta.dx).clamp(-260, 260),
                  offsetY: (_edits.offsetY + details.focalPointDelta.dy).clamp(-320, 320),
                );
              });
            },
            child: WallpaperArtwork(
              item: draft,
              overrideEdits: _edits,
              showOriginal: _compareOriginal,
            ),
          ),
          // Compare original pill badge
          if (_compareOriginal)
            Positioned(
              top: 76,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: const Text(
                      'ORIGINAL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Lock or Home screen overlay (synced with ALL AppState front clock settings)
          IgnorePointer(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (_mode) {
                PreviewMode.clean => const SizedBox.shrink(key: ValueKey('clean')),
                PreviewMode.lockScreen => Padding(
                    key: const ValueKey('lock'),
                    padding: const EdgeInsets.only(bottom: 150),
                    child: LockScreenOverlay(
                      clockStyle: state.clockStyle,
                      useDarkInk: _edits.useDarkInk,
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
                  ),
                PreviewMode.homeScreen => Padding(
                    key: const ValueKey('home'),
                    padding: const EdgeInsets.only(bottom: 150),
                    child: HomeScreenOverlay(useDarkInk: _edits.useDarkInk),
                  ),
              },
            ),
          ),
          // Top floating bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                child: Row(
                  children: [
                    _TopPillBtn(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.16),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final m in PreviewMode.values)
                                      GestureDetector(
                                        onTap: () => setState(() => _mode = m),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _mode == m
                                                ? Colors.white
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Text(
                                            m.label,
                                            style: TextStyle(
                                              color: _mode == m
                                                  ? const Color(0xFF141518)
                                                  : Colors.white,
                                              fontSize: 10.5,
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
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _TopPillBtn(
                      icon: Icons.undo_rounded,
                      active: _undoStack.isNotEmpty,
                      onTap: _undo,
                    ),
                    const SizedBox(width: 4),
                    _TopPillBtn(
                      icon: Icons.redo_rounded,
                      active: _redoStack.isNotEmpty,
                      onTap: _redo,
                    ),
                    const SizedBox(width: 4),
                    _TopPillBtn(
                      icon: Icons.compare_rounded,
                      active: _compareOriginal,
                      accent: theme.accent,
                      onTap: () => setState(() => _compareOriginal = !_compareOriginal),
                    ),
                    const SizedBox(width: 4),
                    _TopPillBtn(
                      icon: _exporting ? Icons.hourglass_top_rounded : Icons.ios_share_rounded,
                      onTap: _handleExportShare,
                    ),
                    const SizedBox(width: 4),
                    _TopPillBtn(
                      icon: _edits.useDarkInk
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      onTap: () {
                        _commitHistorySnapshot();
                        setState(
                          () => _edits = _edits.copyWith(useDarkInk: !_edits.useDarkInk),
                        );
                      },
                    ),
                    const SizedBox(width: 5),
                    GestureDetector(
                      onTap: _saveWithTitle,
                      child: Container(
                        height: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: theme.accent,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Save',
                          style: TextStyle(
                            color: theme.accentForeground,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bottom editing deck
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.78),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    border: Border(
                      top: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 178,
                          child: switch (_tab) {
                            _EditorTab.presets => _buildPresetsTab(draft, theme),
                            _EditorTab.adjust => _buildAdjustTab(theme),
                            _EditorTab.effects => _buildEffectsTab(theme),
                            _EditorTab.text => _buildTextTab(theme),
                            _EditorTab.frame => _buildFrameTab(state, theme),
                          },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (final t in _EditorTab.values)
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _tab = t),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    margin: const EdgeInsets.symmetric(horizontal: 2),
                                    decoration: BoxDecoration(
                                      color: _tab == t
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      t.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _tab == t
                                            ? const Color(0xFF141518)
                                            : Colors.white.withValues(alpha: 0.85),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: _resetAll,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.restart_alt_rounded,
                                  color: Colors.white,
                                  size: 17,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsTab(WallpaperItem draft, AppDesignTheme theme) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: PhotoFilterPreset.values.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final preset = PhotoFilterPreset.values[index];
        final selected = _edits.preset == preset;
        final previewEdits = preset.applyTo(
          const PhotoEditSettings(topScrim: 0, frameStyle: WallpaperFrameStyle.none),
        );
        return GestureDetector(
          onTap: () {
            _commitHistorySnapshot();
            setState(() => _edits = preset.applyTo(_edits));
          },
          child: Column(
            children: [
              Container(
                width: 78,
                height: 124,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? theme.accent : Colors.white.withValues(alpha: 0.2),
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: WallpaperArtwork(
                    item: draft,
                    overrideEdits: previewEdits,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                preset.label,
                style: TextStyle(
                  color: selected ? theme.accent : Colors.white.withValues(alpha: 0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdjustTab(AppDesignTheme theme) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _EditorSlider(
            label: 'Brightness',
            valueLabel: '${(_edits.brightness * 100).round()}%',
            value: _edits.brightness,
            min: -0.4,
            max: 0.4,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(brightness: v)),
          ),
          _EditorSlider(
            label: 'Exposure',
            valueLabel: '${(_edits.exposure * 100).round()}%',
            value: _edits.exposure,
            min: -0.35,
            max: 0.35,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(exposure: v)),
          ),
          _EditorSlider(
            label: 'Contrast',
            valueLabel: '${_edits.contrast.toStringAsFixed(2)}×',
            value: _edits.contrast,
            min: 0.6,
            max: 1.6,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(contrast: v)),
          ),
          _EditorSlider(
            label: 'Saturation',
            valueLabel: '${(_edits.saturation * 100).round()}%',
            value: _edits.saturation,
            min: 0.0,
            max: 1.8,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(saturation: v)),
          ),
          _EditorSlider(
            label: 'Warmth',
            valueLabel: '${(_edits.warmth * 100).round()}',
            value: _edits.warmth,
            min: -0.4,
            max: 0.4,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(warmth: v)),
          ),
          _EditorSlider(
            label: 'Tint',
            valueLabel: '${(_edits.tint * 100).round()}',
            value: _edits.tint,
            min: -0.35,
            max: 0.35,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(tint: v)),
          ),
          _EditorSlider(
            label: 'Fade',
            valueLabel: '${(_edits.fade * 100).round()}%',
            value: _edits.fade,
            min: 0.0,
            max: 0.45,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(fade: v)),
          ),
        ],
      ),
    );
  }

  Widget _buildEffectsTab(AppDesignTheme theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _EditorSlider(
            label: 'Depth Blur',
            valueLabel: '${_edits.blur.round()} px',
            value: _edits.blur,
            min: 0,
            max: 24,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(blur: v)),
          ),
          _EditorSlider(
            label: 'OLED Dim',
            valueLabel: '${(_edits.dim * 100).round()}%',
            value: _edits.dim,
            min: 0,
            max: 0.68,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(dim: v)),
          ),
          _EditorSlider(
            label: 'Vignette',
            valueLabel: '${(_edits.vignette * 100).round()}%',
            value: _edits.vignette,
            min: 0,
            max: 0.8,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(vignette: v)),
          ),
          _EditorSlider(
            label: 'Film Grain',
            valueLabel: '${(_edits.grain * 100).round()}%',
            value: _edits.grain,
            min: 0,
            max: 0.4,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(grain: v)),
          ),
          _EditorSlider(
            label: 'Clock Scrim',
            valueLabel: '${(_edits.topScrim * 100).round()}%',
            value: _edits.topScrim,
            min: 0,
            max: 0.6,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(topScrim: v)),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(
                width: 72,
                child: Text(
                  'Color Wash',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _edits = _edits.copyWith(colorWashOpacity: 0)),
                      child: Container(
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _edits.colorWashOpacity == 0
                                ? theme.accent
                                : Colors.white.withValues(alpha: 0.3),
                            width: _edits.colorWashOpacity == 0 ? 2 : 1,
                          ),
                        ),
                        child: const Icon(Icons.block_rounded, size: 13, color: Colors.white70),
                      ),
                    ),
                    for (final c in _washColors)
                      GestureDetector(
                        onTap: () => setState(
                          () => _edits = _edits.copyWith(
                            colorWashColor: c,
                            colorWashOpacity: _edits.colorWashOpacity == 0
                                ? 0.2
                                : _edits.colorWashOpacity,
                          ),
                        ),
                        child: Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _edits.colorWashOpacity > 0 && _edits.colorWashColor == c
                                  ? theme.accent
                                  : Colors.white.withValues(alpha: 0.25),
                              width: _edits.colorWashOpacity > 0 && _edits.colorWashColor == c
                                  ? 2.5
                                  : 1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (_edits.colorWashOpacity > 0)
            _EditorSlider(
              label: 'Wash Mix',
              valueLabel: '${(_edits.colorWashOpacity * 100).round()}%',
              value: _edits.colorWashOpacity,
              min: 0,
              max: 0.55,
              accent: theme.accent,
              onChanged: (v) => setState(() => _edits = _edits.copyWith(colorWashOpacity: v)),
            ),
        ],
      ),
    );
  }

  Widget _buildTextTab(AppDesignTheme theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _captionController,
                  maxLength: 36,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  onChanged: (v) => setState(() => _edits = _edits.copyWith(captionText: v)),
                  decoration: InputDecoration(
                    hintText: 'Add a quote, name, or date...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 12.5),
                    counterText: '',
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.1),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(
                  () => _edits = _edits.copyWith(captionBackdrop: !_edits.captionBackdrop),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(
                    color: _edits.captionBackdrop
                        ? theme.accent
                        : Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Pill',
                    style: TextStyle(
                      color: _edits.captionBackdrop ? theme.accentForeground : Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final s in CaptionStyle.values) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _edits = _edits.copyWith(captionStyle: s)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: _edits.captionStyle == s
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        s.label,
                        style: TextStyle(
                          color: _edits.captionStyle == s
                              ? const Color(0xFF141518)
                              : Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                if (s != CaptionStyle.values.last) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final p in CaptionPosition.values) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _edits = _edits.copyWith(captionPosition: p)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: _edits.captionPosition == p
                            ? theme.accent
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        p.label,
                        style: TextStyle(
                          color: _edits.captionPosition == p
                              ? theme.accentForeground
                              : Colors.white70,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                if (p != CaptionPosition.values.last) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 6),
          _EditorSlider(
            label: 'Text Size',
            valueLabel: '${_edits.captionSize.round()}',
            value: _edits.captionSize,
            min: 12,
            max: 36,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(captionSize: v)),
          ),
          Row(
            children: [
              const SizedBox(
                width: 72,
                child: Text(
                  'Color',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              for (final c in _captionColors)
                GestureDetector(
                  onTap: () => setState(() => _edits = _edits.copyWith(captionColor: c)),
                  child: Container(
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _edits.captionColor == c
                            ? theme.accent
                            : Colors.white.withValues(alpha: 0.3),
                        width: _edits.captionColor == c ? 2.5 : 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFrameTab(AppState state, AppDesignTheme theme) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in WallpaperFrameStyle.values) ...[
                  GestureDetector(
                    onTap: () => setState(() => _edits = _edits.copyWith(frameStyle: f)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                      decoration: BoxDecoration(
                        color: _edits.frameStyle == f
                            ? theme.accent
                            : Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        f.label,
                        style: TextStyle(
                          color: _edits.frameStyle == f
                              ? theme.accentForeground
                              : Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          if (_edits.frameStyle != WallpaperFrameStyle.none) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox(
                  width: 72,
                  child: Text(
                    'Border',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                for (final c in _frameColors)
                  GestureDetector(
                    onTap: () => setState(() => _edits = _edits.copyWith(frameColor: c)),
                    child: Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(right: 9),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _edits.frameColor == c
                              ? theme.accent
                              : Colors.white.withValues(alpha: 0.3),
                          width: _edits.frameColor == c ? 2.5 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            _EditorSlider(
              label: 'Thickness',
              valueLabel: '${_edits.frameThickness.round()} px',
              value: _edits.frameThickness,
              min: 4,
              max: 26,
              accent: theme.accent,
              onChanged: (v) => setState(() => _edits = _edits.copyWith(frameThickness: v)),
            ),
            _EditorSlider(
              label: 'Corners',
              valueLabel: '${_edits.frameRadius.round()} px',
              value: _edits.frameRadius,
              min: 0,
              max: 34,
              accent: theme.accent,
              onChanged: (v) => setState(() => _edits = _edits.copyWith(frameRadius: v)),
            ),
          ],
          _EditorSlider(
            label: 'Zoom',
            valueLabel: '${_edits.scale.toStringAsFixed(2)}×',
            value: _edits.scale,
            min: 0.85,
            max: 3.0,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(scale: v)),
          ),
          _EditorSlider(
            label: 'Tilt',
            valueLabel: '${_edits.tiltDegrees.round()}°',
            value: _edits.tiltDegrees,
            min: -20,
            max: 20,
            accent: theme.accent,
            onChanged: (v) => setState(() => _edits = _edits.copyWith(tiltDegrees: v)),
          ),
          Row(
            children: [
              Expanded(
                child: _ActionChip(
                  icon: Icons.rotate_right_rounded,
                  label: '90°',
                  onTap: () => setState(
                    () => _edits = _edits.copyWith(
                      quarterTurns: (_edits.quarterTurns + 1) % 4,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ActionChip(
                  icon: Icons.flip_rounded,
                  label: 'Flip H',
                  onTap: () => setState(
                    () => _edits = _edits.copyWith(
                      flipHorizontal: !_edits.flipHorizontal,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ActionChip(
                  icon: Icons.swap_vert_rounded,
                  label: 'Flip V',
                  onTap: () => setState(
                    () => _edits = _edits.copyWith(
                      flipVertical: !_edits.flipVertical,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ActionChip(
                  icon: Icons.center_focus_strong_rounded,
                  label: 'Center',
                  onTap: () => setState(
                    () => _edits = _edits.copyWith(
                      scale: 1.0,
                      offsetX: 0,
                      offsetY: 0,
                      tiltDegrees: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final k in ClockStyle.values) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => state.setClockStyle(k),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: state.clockStyle == k
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        k.label,
                        style: TextStyle(
                          color: state.clockStyle == k
                              ? const Color(0xFF141518)
                              : Colors.white70,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                if (k != ClockStyle.values.last) const SizedBox(width: 5),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _EditorSlider extends StatelessWidget {
  const _EditorSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.accent,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final Color accent;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: accent,
                thumbColor: accent,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 13),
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
            width: 46,
            child: Text(
              valueLabel,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopPillBtn extends StatelessWidget {
  const _TopPillBtn({
    required this.icon,
    required this.onTap,
    this.active = false,
    this.accent,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? (accent ?? Colors.white).withValues(alpha: 0.28)
                  : Colors.black.withValues(alpha: 0.45),
              border: Border.all(
                color: active
                    ? (accent ?? Colors.white)
                    : Colors.white.withValues(alpha: 0.18),
              ),
            ),
            child: Icon(
              icon,
              size: 17,
              color: active ? (accent ?? Colors.white) : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
