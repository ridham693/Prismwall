import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

enum WallpaperCategory {
  all,
  minimalist,
  abstract3d,
  anime,
  amoled,
  nature,
  botanical,
  personal,
}

extension WallpaperCategoryX on WallpaperCategory {
  String get label => switch (this) {
        WallpaperCategory.all => 'All',
        WallpaperCategory.minimalist => 'Minimalist',
        WallpaperCategory.abstract3d => 'Abstract 3D',
        WallpaperCategory.anime => 'Anime',
        WallpaperCategory.amoled => 'AMOLED',
        WallpaperCategory.nature => 'Nature',
        WallpaperCategory.botanical => 'Botanical',
        WallpaperCategory.personal => 'My Photos',
      };
}

enum ColorTone {
  warm,
  cool,
  dark,
  emerald,
  neutral,
}

extension ColorToneX on ColorTone {
  String get label => switch (this) {
        ColorTone.warm => 'Warm',
        ColorTone.cool => 'Cool',
        ColorTone.dark => 'Dark',
        ColorTone.emerald => 'Green',
        ColorTone.neutral => 'Neutral',
      };

  Color get swatchColor => switch (this) {
        ColorTone.warm => const Color(0xFFD68C5C),
        ColorTone.cool => const Color(0xFF5C8FA8),
        ColorTone.dark => const Color(0xFF1E2228),
        ColorTone.emerald => const Color(0xFF4D8A6B),
        ColorTone.neutral => const Color(0xFFD8D2C6),
      };
}

enum ProceduralPattern {
  meshAura,
  topoContour,
  prismHorizon,
  minimalArch,
  silkWaves,
  auroraCurtain,
  prismBeams,
  starfield,
  botanicalLeaf,
  paperCollage,
  eclipseDomain,
  energyBurst,
  colossalWall,
  crestWave,
  emberSky,
  monolithGate,
}

extension ProceduralPatternX on ProceduralPattern {
  String get label => switch (this) {
        ProceduralPattern.meshAura => 'Mesh Aura',
        ProceduralPattern.topoContour => 'Contours',
        ProceduralPattern.prismHorizon => 'Horizon',
        ProceduralPattern.minimalArch => 'Arch',
        ProceduralPattern.silkWaves => 'Silk Waves',
        ProceduralPattern.auroraCurtain => 'Aurora',
        ProceduralPattern.prismBeams => 'OLED Beams',
        ProceduralPattern.starfield => 'Starfield',
        ProceduralPattern.botanicalLeaf => 'Botanical',
        ProceduralPattern.paperCollage => 'Collage',
        ProceduralPattern.eclipseDomain => 'Eclipse',
        ProceduralPattern.energyBurst => 'Energy Burst',
        ProceduralPattern.colossalWall => 'Horizon Wall',
        ProceduralPattern.crestWave => 'Sea Wave',
        ProceduralPattern.emberSky => 'Ember Sky',
        ProceduralPattern.monolithGate => 'Gate Portal',
      };
}

enum Scene3DType {
  cubeMatrix,
  wireGlobe,
  cyberGrid,
  prismRings,
  crystalPoly,
  hyperTunnel,
}

extension Scene3DTypeX on Scene3DType {
  String get label => switch (this) {
        Scene3DType.cubeMatrix => 'Cubes',
        Scene3DType.wireGlobe => 'Globe',
        Scene3DType.cyberGrid => 'Grid',
        Scene3DType.prismRings => 'Gyro',
        Scene3DType.crystalPoly => 'Crystal',
        Scene3DType.hyperTunnel => 'Tunnel',
      };
}

enum Scene3DRenderMode {
  shaded,
  wireframe,
  glass,
}

extension Scene3DRenderModeX on Scene3DRenderMode {
  String get label => switch (this) {
        Scene3DRenderMode.shaded => 'Shaded',
        Scene3DRenderMode.wireframe => 'Wire',
        Scene3DRenderMode.glass => 'Glass',
      };
}

@immutable
class Scene3DConfig {
  const Scene3DConfig({
    required this.type,
    required this.colors,
    this.renderMode = Scene3DRenderMode.shaded,
    this.rotX = 0.35,
    this.rotY = 0.55,
    this.rotZ = 0.0,
    this.zoom = 1.0,
    this.depth = 1.0,
    this.glow = 0.65,
    this.starDensity = 0.6,
    this.autoOrbit = true,
    this.orbitSpeed = 0.85,
  });

  final Scene3DType type;
  final List<Color> colors;
  final Scene3DRenderMode renderMode;
  final double rotX;
  final double rotY;
  final double rotZ;
  final double zoom;
  final double depth;
  final double glow;
  final double starDensity;
  final bool autoOrbit;
  final double orbitSpeed;

  Scene3DConfig copyWith({
    Scene3DType? type,
    List<Color>? colors,
    Scene3DRenderMode? renderMode,
    double? rotX,
    double? rotY,
    double? rotZ,
    double? zoom,
    double? depth,
    double? glow,
    double? starDensity,
    bool? autoOrbit,
    double? orbitSpeed,
  }) {
    return Scene3DConfig(
      type: type ?? this.type,
      colors: colors ?? this.colors,
      renderMode: renderMode ?? this.renderMode,
      rotX: rotX ?? this.rotX,
      rotY: rotY ?? this.rotY,
      rotZ: rotZ ?? this.rotZ,
      zoom: zoom ?? this.zoom,
      depth: depth ?? this.depth,
      glow: glow ?? this.glow,
      starDensity: starDensity ?? this.starDensity,
      autoOrbit: autoOrbit ?? this.autoOrbit,
      orbitSpeed: orbitSpeed ?? this.orbitSpeed,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'colors': colors.map((c) => c.toARGB32()).toList(growable: false),
        'renderMode': renderMode.name,
        'rotX': rotX,
        'rotY': rotY,
        'rotZ': rotZ,
        'zoom': zoom,
        'depth': depth,
        'glow': glow,
        'starDensity': starDensity,
        'autoOrbit': autoOrbit,
        'orbitSpeed': orbitSpeed,
      };

  static Scene3DConfig fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String?;
    final modeName = json['renderMode'] as String?;
    final rawColors = (json['colors'] as List<dynamic>?) ?? const [];
    return Scene3DConfig(
      type: Scene3DType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => Scene3DType.cubeMatrix,
      ),
      colors: rawColors.isEmpty
          ? const [Color(0xFF0B1020), Color(0xFF22D3EE), Color(0xFF818CF8)]
          : rawColors.map((v) => Color((v as num).toInt())).toList(),
      renderMode: Scene3DRenderMode.values.firstWhere(
        (e) => e.name == modeName,
        orElse: () => Scene3DRenderMode.shaded,
      ),
      rotX: (json['rotX'] as num?)?.toDouble() ?? 0.35,
      rotY: (json['rotY'] as num?)?.toDouble() ?? 0.55,
      rotZ: (json['rotZ'] as num?)?.toDouble() ?? 0.0,
      zoom: (json['zoom'] as num?)?.toDouble() ?? 1.0,
      depth: (json['depth'] as num?)?.toDouble() ?? 1.0,
      glow: (json['glow'] as num?)?.toDouble() ?? 0.65,
      starDensity: (json['starDensity'] as num?)?.toDouble() ?? 0.6,
      autoOrbit: (json['autoOrbit'] as bool?) ?? true,
      orbitSpeed: (json['orbitSpeed'] as num?)?.toDouble() ?? 0.85,
    );
  }
}

enum PhotoFilterPreset {
  original,
  warmFilm,
  goldenHour,
  noir,
  moody,
  vibrant,
  coolMist,
  tealOrange,
  vintageFade,
  cyberNeon,
}

extension PhotoFilterPresetX on PhotoFilterPreset {
  String get label => switch (this) {
        PhotoFilterPreset.original => 'Original',
        PhotoFilterPreset.warmFilm => 'Warm Film',
        PhotoFilterPreset.goldenHour => 'Golden',
        PhotoFilterPreset.noir => 'Noir B&W',
        PhotoFilterPreset.moody => 'Moody',
        PhotoFilterPreset.vibrant => 'Vibrant',
        PhotoFilterPreset.coolMist => 'Cool Mist',
        PhotoFilterPreset.tealOrange => 'Cinema',
        PhotoFilterPreset.vintageFade => 'Vintage',
        PhotoFilterPreset.cyberNeon => 'Cyber',
      };

  PhotoEditSettings applyTo(PhotoEditSettings base) {
    return switch (this) {
      PhotoFilterPreset.original => base.copyWith(
          preset: this,
          brightness: 0,
          exposure: 0,
          contrast: 1.0,
          saturation: 1.0,
          warmth: 0,
          tint: 0,
          fade: 0,
          vignette: 0,
          grain: 0,
          colorWashOpacity: 0,
        ),
      PhotoFilterPreset.warmFilm => base.copyWith(
          preset: this,
          brightness: 0.03,
          exposure: 0.02,
          contrast: 1.08,
          saturation: 1.12,
          warmth: 0.28,
          tint: 0.04,
          fade: 0.08,
          vignette: 0.24,
          grain: 0.14,
          colorWashOpacity: 0,
        ),
      PhotoFilterPreset.goldenHour => base.copyWith(
          preset: this,
          brightness: 0.05,
          exposure: 0.08,
          contrast: 1.04,
          saturation: 1.18,
          warmth: 0.36,
          tint: 0.08,
          fade: 0.12,
          vignette: 0.18,
          grain: 0.08,
          colorWashColor: const Color(0xFFD99455),
          colorWashOpacity: 0.14,
        ),
      PhotoFilterPreset.noir => base.copyWith(
          preset: this,
          brightness: 0.02,
          exposure: 0.04,
          contrast: 1.26,
          saturation: 0.0,
          warmth: 0,
          tint: 0,
          fade: 0.06,
          vignette: 0.36,
          grain: 0.18,
          colorWashOpacity: 0,
        ),
      PhotoFilterPreset.moody => base.copyWith(
          preset: this,
          brightness: -0.06,
          exposure: -0.04,
          contrast: 1.20,
          saturation: 0.72,
          warmth: -0.08,
          tint: -0.06,
          fade: 0.16,
          vignette: 0.44,
          grain: 0.12,
          colorWashColor: const Color(0xFF1F3338),
          colorWashOpacity: 0.18,
        ),
      PhotoFilterPreset.vibrant => base.copyWith(
          preset: this,
          brightness: 0.04,
          exposure: 0.05,
          contrast: 1.16,
          saturation: 1.42,
          warmth: 0.06,
          tint: 0,
          fade: 0,
          vignette: 0.08,
          grain: 0,
          colorWashOpacity: 0,
        ),
      PhotoFilterPreset.coolMist => base.copyWith(
          preset: this,
          brightness: 0.05,
          exposure: 0.04,
          contrast: 0.96,
          saturation: 0.84,
          warmth: -0.28,
          tint: -0.05,
          fade: 0.14,
          vignette: 0.14,
          grain: 0.06,
          colorWashColor: const Color(0xFF5D8AA8),
          colorWashOpacity: 0.12,
        ),
      PhotoFilterPreset.tealOrange => base.copyWith(
          preset: this,
          brightness: 0.01,
          exposure: 0.02,
          contrast: 1.22,
          saturation: 1.16,
          warmth: 0.22,
          tint: -0.10,
          fade: 0.05,
          vignette: 0.30,
          grain: 0.10,
          colorWashColor: const Color(0xFF287C87),
          colorWashOpacity: 0.16,
        ),
      PhotoFilterPreset.vintageFade => base.copyWith(
          preset: this,
          brightness: 0.04,
          exposure: 0.02,
          contrast: 0.88,
          saturation: 0.78,
          warmth: 0.24,
          tint: 0.06,
          fade: 0.34,
          vignette: 0.28,
          grain: 0.22,
          colorWashColor: const Color(0xFFCBB18B),
          colorWashOpacity: 0.16,
        ),
      PhotoFilterPreset.cyberNeon => base.copyWith(
          preset: this,
          brightness: -0.03,
          exposure: 0.02,
          contrast: 1.32,
          saturation: 1.48,
          warmth: -0.24,
          tint: 0.16,
          fade: 0.02,
          vignette: 0.38,
          grain: 0.10,
          colorWashColor: const Color(0xFF00B8B0),
          colorWashOpacity: 0.18,
        ),
    };
  }
}

enum WallpaperFrameStyle {
  none,
  softBorder,
  polaroid,
  editorial,
  cinema,
  floatingCard,
}

extension WallpaperFrameStyleX on WallpaperFrameStyle {
  String get label => switch (this) {
        WallpaperFrameStyle.none => 'None',
        WallpaperFrameStyle.softBorder => 'Soft',
        WallpaperFrameStyle.polaroid => 'Mat',
        WallpaperFrameStyle.editorial => 'Editorial',
        WallpaperFrameStyle.cinema => 'Cinema',
        WallpaperFrameStyle.floatingCard => 'Card',
      };
}

enum CaptionStyle {
  cleanSans,
  editorialSerif,
  boldCaps,
  mono,
}

extension CaptionStyleX on CaptionStyle {
  String get label => switch (this) {
        CaptionStyle.cleanSans => 'Sans',
        CaptionStyle.editorialSerif => 'Serif',
        CaptionStyle.boldCaps => 'Caps',
        CaptionStyle.mono => 'Mono',
      };
}

enum CaptionPosition {
  top,
  center,
  lower,
  bottom,
}

extension CaptionPositionX on CaptionPosition {
  String get label => switch (this) {
        CaptionPosition.top => 'Top',
        CaptionPosition.center => 'Center',
        CaptionPosition.lower => 'Lower',
        CaptionPosition.bottom => 'Bottom',
      };
}

@immutable
class PhotoEditSettings {
  const PhotoEditSettings({
    this.scale = 1.0,
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.quarterTurns = 0,
    this.tiltDegrees = 0.0,
    this.flipHorizontal = false,
    this.flipVertical = false,
    this.preset = PhotoFilterPreset.original,
    this.brightness = 0.0,
    this.exposure = 0.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.warmth = 0.0,
    this.tint = 0.0,
    this.fade = 0.0,
    this.blur = 0.0,
    this.dim = 0.0,
    this.vignette = 0.0,
    this.grain = 0.0,
    this.topScrim = 0.18,
    this.colorWashColor = const Color(0xFF287C87),
    this.colorWashOpacity = 0.0,
    this.frameStyle = WallpaperFrameStyle.none,
    this.frameColor = const Color(0xFFF7F4EE),
    this.frameThickness = 12.0,
    this.frameRadius = 16.0,
    this.captionText = '',
    this.captionStyle = CaptionStyle.cleanSans,
    this.captionPosition = CaptionPosition.lower,
    this.captionSize = 20.0,
    this.captionColor = Colors.white,
    this.captionBackdrop = false,
    this.useDarkInk = false,
  });

  final double scale;
  final double offsetX;
  final double offsetY;
  final int quarterTurns;
  final double tiltDegrees; // -20 .. +20
  final bool flipHorizontal;
  final bool flipVertical;
  final PhotoFilterPreset preset;
  final double brightness; // -0.4 .. +0.4
  final double exposure; // -0.35 .. +0.35
  final double contrast; // 0.6 .. 1.6
  final double saturation; // 0.0 .. 1.8
  final double warmth; // -0.4 .. +0.4
  final double tint; // -0.35 (green) .. +0.35 (rose)
  final double fade; // 0 .. 0.45 (lifts blacks)
  final double blur; // 0 .. 24
  final double dim; // 0 .. 0.7
  final double vignette; // 0 .. 0.8
  final double grain; // 0 .. 0.4
  final double topScrim; // 0 .. 0.65
  final Color colorWashColor;
  final double colorWashOpacity; // 0 .. 0.55
  final WallpaperFrameStyle frameStyle;
  final Color frameColor;
  final double frameThickness; // 4 .. 28
  final double frameRadius; // 0 .. 36
  final String captionText;
  final CaptionStyle captionStyle;
  final CaptionPosition captionPosition;
  final double captionSize; // 12 .. 36
  final Color captionColor;
  final bool captionBackdrop;
  final bool useDarkInk;

  PhotoEditSettings copyWith({
    double? scale,
    double? offsetX,
    double? offsetY,
    int? quarterTurns,
    double? tiltDegrees,
    bool? flipHorizontal,
    bool? flipVertical,
    PhotoFilterPreset? preset,
    double? brightness,
    double? exposure,
    double? contrast,
    double? saturation,
    double? warmth,
    double? tint,
    double? fade,
    double? blur,
    double? dim,
    double? vignette,
    double? grain,
    double? topScrim,
    Color? colorWashColor,
    double? colorWashOpacity,
    WallpaperFrameStyle? frameStyle,
    Color? frameColor,
    double? frameThickness,
    double? frameRadius,
    String? captionText,
    CaptionStyle? captionStyle,
    CaptionPosition? captionPosition,
    double? captionSize,
    Color? captionColor,
    bool? captionBackdrop,
    bool? useDarkInk,
  }) {
    return PhotoEditSettings(
      scale: scale ?? this.scale,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
      quarterTurns: quarterTurns ?? this.quarterTurns,
      tiltDegrees: tiltDegrees ?? this.tiltDegrees,
      flipHorizontal: flipHorizontal ?? this.flipHorizontal,
      flipVertical: flipVertical ?? this.flipVertical,
      preset: preset ?? this.preset,
      brightness: brightness ?? this.brightness,
      exposure: exposure ?? this.exposure,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      warmth: warmth ?? this.warmth,
      tint: tint ?? this.tint,
      fade: fade ?? this.fade,
      blur: blur ?? this.blur,
      dim: dim ?? this.dim,
      vignette: vignette ?? this.vignette,
      grain: grain ?? this.grain,
      topScrim: topScrim ?? this.topScrim,
      colorWashColor: colorWashColor ?? this.colorWashColor,
      colorWashOpacity: colorWashOpacity ?? this.colorWashOpacity,
      frameStyle: frameStyle ?? this.frameStyle,
      frameColor: frameColor ?? this.frameColor,
      frameThickness: frameThickness ?? this.frameThickness,
      frameRadius: frameRadius ?? this.frameRadius,
      captionText: captionText ?? this.captionText,
      captionStyle: captionStyle ?? this.captionStyle,
      captionPosition: captionPosition ?? this.captionPosition,
      captionSize: captionSize ?? this.captionSize,
      captionColor: captionColor ?? this.captionColor,
      captionBackdrop: captionBackdrop ?? this.captionBackdrop,
      useDarkInk: useDarkInk ?? this.useDarkInk,
    );
  }

  /// Computes a combined 4×5 color grading matrix for ColorFilter.matrix.
  List<double> buildColorMatrix() {
    final s = saturation;
    final expGain = 1.0 + exposure * 0.85;
    final c = contrast * expGain;
    final b = brightness * 255.0;
    final fadeLift = fade * 72.0;
    final tOffset = (1.0 - contrast) * 128.0 + b + fadeLift;

    const rw = 0.2126;
    const gw = 0.7152;
    const bw = 0.0722;

    final invS = 1.0 - s;
    final rWarm = 1.0 + warmth * 0.28 + tint * 0.14;
    final gTint = 1.0 - tint * 0.18;
    final bWarm = 1.0 - warmth * 0.28 + tint * 0.12;

    final m00 = (rw * invS + s) * c * rWarm;
    final m01 = (gw * invS) * c * rWarm;
    final m02 = (bw * invS) * c * rWarm;

    final m10 = (rw * invS) * c * gTint;
    final m11 = (gw * invS + s) * c * gTint;
    final m12 = (bw * invS) * c * gTint;

    final m20 = (rw * invS) * c * bWarm;
    final m21 = (gw * invS) * c * bWarm;
    final m22 = (bw * invS + s) * c * bWarm;

    return <double>[
      m00, m01, m02, 0, tOffset + warmth * 14 + tint * 10,
      m10, m11, m12, 0, tOffset - tint * 12,
      m20, m21, m22, 0, tOffset - warmth * 14 + tint * 8,
      0, 0, 0, 1, 0,
    ];
  }

  Map<String, dynamic> toJson() => {
        'scale': scale,
        'offsetX': offsetX,
        'offsetY': offsetY,
        'quarterTurns': quarterTurns,
        'tiltDegrees': tiltDegrees,
        'flipHorizontal': flipHorizontal,
        'flipVertical': flipVertical,
        'preset': preset.name,
        'brightness': brightness,
        'exposure': exposure,
        'contrast': contrast,
        'saturation': saturation,
        'warmth': warmth,
        'tint': tint,
        'fade': fade,
        'blur': blur,
        'dim': dim,
        'vignette': vignette,
        'grain': grain,
        'topScrim': topScrim,
        'colorWashColor': colorWashColor.toARGB32(),
        'colorWashOpacity': colorWashOpacity,
        'frameStyle': frameStyle.name,
        'frameColor': frameColor.toARGB32(),
        'frameThickness': frameThickness,
        'frameRadius': frameRadius,
        'captionText': captionText,
        'captionStyle': captionStyle.name,
        'captionPosition': captionPosition.name,
        'captionSize': captionSize,
        'captionColor': captionColor.toARGB32(),
        'captionBackdrop': captionBackdrop,
        'useDarkInk': useDarkInk,
      };

  static PhotoEditSettings fromJson(Map<String, dynamic> json) {
    return PhotoEditSettings(
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      offsetX: (json['offsetX'] as num?)?.toDouble() ?? 0.0,
      offsetY: (json['offsetY'] as num?)?.toDouble() ?? 0.0,
      quarterTurns: (json['quarterTurns'] as num?)?.toInt() ?? 0,
      tiltDegrees: (json['tiltDegrees'] as num?)?.toDouble() ?? 0.0,
      flipHorizontal: (json['flipHorizontal'] as bool?) ?? false,
      flipVertical: (json['flipVertical'] as bool?) ?? false,
      preset: PhotoFilterPreset.values.firstWhere(
        (e) => e.name == json['preset'],
        orElse: () => PhotoFilterPreset.original,
      ),
      brightness: (json['brightness'] as num?)?.toDouble() ?? 0.0,
      exposure: (json['exposure'] as num?)?.toDouble() ?? 0.0,
      contrast: (json['contrast'] as num?)?.toDouble() ?? 1.0,
      saturation: (json['saturation'] as num?)?.toDouble() ?? 1.0,
      warmth: (json['warmth'] as num?)?.toDouble() ?? 0.0,
      tint: (json['tint'] as num?)?.toDouble() ?? 0.0,
      fade: (json['fade'] as num?)?.toDouble() ?? 0.0,
      blur: (json['blur'] as num?)?.toDouble() ?? 0.0,
      dim: (json['dim'] as num?)?.toDouble() ?? 0.0,
      vignette: (json['vignette'] as num?)?.toDouble() ?? 0.0,
      grain: (json['grain'] as num?)?.toDouble() ?? 0.0,
      topScrim: (json['topScrim'] as num?)?.toDouble() ?? 0.18,
      colorWashColor: json['colorWashColor'] != null
          ? Color((json['colorWashColor'] as num).toInt())
          : const Color(0xFF287C87),
      colorWashOpacity: (json['colorWashOpacity'] as num?)?.toDouble() ?? 0.0,
      frameStyle: WallpaperFrameStyle.values.firstWhere(
        (e) => e.name == json['frameStyle'],
        orElse: () => WallpaperFrameStyle.none,
      ),
      frameColor: json['frameColor'] != null
          ? Color((json['frameColor'] as num).toInt())
          : const Color(0xFFF7F4EE),
      frameThickness: (json['frameThickness'] as num?)?.toDouble() ?? 12.0,
      frameRadius: (json['frameRadius'] as num?)?.toDouble() ?? 16.0,
      captionText: (json['captionText'] as String?) ?? '',
      captionStyle: CaptionStyle.values.firstWhere(
        (e) => e.name == json['captionStyle'],
        orElse: () => CaptionStyle.cleanSans,
      ),
      captionPosition: CaptionPosition.values.firstWhere(
        (e) => e.name == json['captionPosition'],
        orElse: () => CaptionPosition.lower,
      ),
      captionSize: (json['captionSize'] as num?)?.toDouble() ?? 20.0,
      captionColor: json['captionColor'] != null
          ? Color((json['captionColor'] as num).toInt())
          : Colors.white,
      captionBackdrop: (json['captionBackdrop'] as bool?) ?? false,
      useDarkInk: (json['useDarkInk'] as bool?) ?? false,
    );
  }
}

@immutable
class ProceduralWallpaperConfig {
  const ProceduralWallpaperConfig({
    required this.pattern,
    required this.colors,
    required this.seed,
    this.grain = 0.14,
  });

  final ProceduralPattern pattern;
  final List<Color> colors;
  final int seed;
  final double grain;

  Map<String, dynamic> toJson() => {
        'pattern': pattern.name,
        'colors': colors.map((c) => c.toARGB32()).toList(growable: false),
        'seed': seed,
        'grain': grain,
      };

  static ProceduralWallpaperConfig fromJson(Map<String, dynamic> json) {
    final rawColors = (json['colors'] as List<dynamic>?) ?? const [];
    return ProceduralWallpaperConfig(
      pattern: ProceduralPattern.values.firstWhere(
        (e) => e.name == json['pattern'],
        orElse: () => ProceduralPattern.meshAura,
      ),
      colors: rawColors.isEmpty
          ? const [Color(0xFF0E141B), Color(0xFF2B6073), Color(0xFFD68C5C)]
          : rawColors.map((v) => Color((v as num).toInt())).toList(),
      seed: (json['seed'] as num?)?.toInt() ?? 1,
      grain: (json['grain'] as num?)?.toDouble() ?? 0.14,
    );
  }
}

@immutable
class WallpaperItem {
  const WallpaperItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.tones,
    required this.palette,
    required this.setId,
    required this.isLightTop,
    required this.description,
    this.assetPath,
    this.procedural,
    this.scene3d,
    this.imageBytes,
    this.localFileName,
    this.photoEdits,
    this.artist = 'PrismWall Studio',
    this.resolution = '2160 × 3840',
    this.aspectRatio = 0.62,
    this.isFeatured = false,
  }) : assert(
          assetPath != null ||
              procedural != null ||
              scene3d != null ||
              imageBytes != null,
        );

  final String id;
  final String title;
  final String subtitle;
  final WallpaperCategory category;
  final List<ColorTone> tones;
  final List<Color> palette;
  final String setId;
  final bool isLightTop;
  final String description;
  final String? assetPath;
  final ProceduralWallpaperConfig? procedural;
  final Scene3DConfig? scene3d;
  final Uint8List? imageBytes;
  final String? localFileName;
  final PhotoEditSettings? photoEdits;
  final String artist;
  final String resolution;
  final double aspectRatio;
  final bool isFeatured;

  bool get isCustom => procedural != null || scene3d != null || imageBytes != null;
  bool get isUserPhoto => imageBytes != null;
  bool get is3D => scene3d != null;

  WallpaperItem copyWith({
    String? title,
    String? subtitle,
    bool? isLightTop,
    String? description,
    Scene3DConfig? scene3d,
    String? localFileName,
    PhotoEditSettings? photoEdits,
  }) {
    return WallpaperItem(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      category: category,
      tones: tones,
      palette: palette,
      setId: setId,
      isLightTop: isLightTop ?? this.isLightTop,
      description: description ?? this.description,
      assetPath: assetPath,
      procedural: procedural,
      scene3d: scene3d ?? this.scene3d,
      imageBytes: imageBytes,
      localFileName: localFileName ?? this.localFileName,
      photoEdits: photoEdits ?? this.photoEdits,
      artist: artist,
      resolution: resolution,
      aspectRatio: aspectRatio,
      isFeatured: isFeatured,
    );
  }

  Map<String, dynamic> toCustomJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'category': category.name,
        'tones': tones.map((t) => t.name).toList(growable: false),
        'palette': palette.map((c) => c.toARGB32()).toList(growable: false),
        'setId': setId,
        'isLightTop': isLightTop,
        'description': description,
        'assetPath': assetPath,
        'procedural': procedural?.toJson(),
        'scene3d': scene3d?.toJson(),
        'localFileName': localFileName,
        'photoEdits': photoEdits?.toJson(),
        'artist': artist,
        'resolution': resolution,
        'aspectRatio': aspectRatio,
      };

  static WallpaperItem? fromCustomJson(
    Map<String, dynamic> json, {
    Uint8List? imageBytes,
  }) {
    final proceduralMap = json['procedural'] as Map<String, dynamic>?;
    final scene3dMap = json['scene3d'] as Map<String, dynamic>?;
    final assetPath = json['assetPath'] as String?;
    if (proceduralMap == null &&
        scene3dMap == null &&
        assetPath == null &&
        imageBytes == null) {
      return null;
    }
    final rawTones = (json['tones'] as List<dynamic>?) ?? const [];
    final rawPalette = (json['palette'] as List<dynamic>?) ?? const [];
    return WallpaperItem(
      id: (json['id'] as String?) ?? 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: (json['title'] as String?) ?? 'Custom Wallpaper',
      subtitle: (json['subtitle'] as String?) ?? 'Studio Export',
      category: WallpaperCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => WallpaperCategory.personal,
      ),
      tones: rawTones
          .map(
            (name) => ColorTone.values.firstWhere(
              (t) => t.name == name,
              orElse: () => ColorTone.neutral,
            ),
          )
          .toList(),
      palette: rawPalette.isEmpty
          ? const [Color(0xFF1E2228), Color(0xFFD68C5C)]
          : rawPalette.map((v) => Color((v as num).toInt())).toList(),
      setId: (json['setId'] as String?) ?? 'custom_studio',
      isLightTop: (json['isLightTop'] as bool?) ?? false,
      description: (json['description'] as String?) ?? '',
      assetPath: assetPath,
      procedural: proceduralMap != null
          ? ProceduralWallpaperConfig.fromJson(proceduralMap)
          : null,
      scene3d: scene3dMap != null ? Scene3DConfig.fromJson(scene3dMap) : null,
      imageBytes: imageBytes,
      localFileName: json['localFileName'] as String?,
      photoEdits: json['photoEdits'] is Map<String, dynamic>
          ? PhotoEditSettings.fromJson(json['photoEdits'] as Map<String, dynamic>)
          : null,
      artist: (json['artist'] as String?) ?? 'You',
      resolution: (json['resolution'] as String?) ?? '2160 × 3840',
      aspectRatio: (json['aspectRatio'] as num?)?.toDouble() ?? 0.62,
    );
  }
}

@immutable
class WallpaperSet {
  const WallpaperSet({
    required this.id,
    required this.title,
    required this.tagline,
    required this.description,
    required this.category,
    required this.wallpaperIds,
    required this.accent,
  });

  final String id;
  final String title;
  final String tagline;
  final String description;
  final WallpaperCategory category;
  final List<String> wallpaperIds;
  final Color accent;
}

@immutable
class UserCollection {
  const UserCollection({
    required this.id,
    required this.name,
    required this.wallpaperIds,
    required this.createdAt,
  });

  final String id;
  final String name;
  final List<String> wallpaperIds;
  final DateTime createdAt;

  UserCollection copyWith({
    String? name,
    List<String>? wallpaperIds,
  }) {
    return UserCollection(
      id: id,
      name: name ?? this.name,
      wallpaperIds: wallpaperIds ?? this.wallpaperIds,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'wallpaperIds': wallpaperIds,
        'createdAt': createdAt.toIso8601String(),
      };

  static UserCollection fromJson(Map<String, dynamic> json) {
    final ids = (json['wallpaperIds'] as List<dynamic>?) ?? const [];
    return UserCollection(
      id: (json['id'] as String?) ?? 'col_${DateTime.now().millisecondsSinceEpoch}',
      name: (json['name'] as String?) ?? 'Collection',
      wallpaperIds: ids.map((e) => e.toString()).toList(),
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
