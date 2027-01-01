import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';
import 'procedural_wallpaper_painter.dart';
import 'scene_3d_painter.dart';

class WallpaperArtwork extends StatelessWidget {
  const WallpaperArtwork({
    super.key,
    required this.item,
    this.fit = BoxFit.cover,
    this.blurSigma = 0,
    this.dimOpacity = 0,
    this.overrideEdits,
    this.overrideScene3d,
    this.animate3d = false,
    this.interactive3d = false,
    this.on3dAngleChanged,
    this.showOriginal = false,
    this.cacheWidth,
  });

  final WallpaperItem item;
  final BoxFit fit;
  final double blurSigma;
  final double dimOpacity;
  final PhotoEditSettings? overrideEdits;
  final Scene3DConfig? overrideScene3d;
  final bool animate3d;
  final bool interactive3d;
  final void Function(double rotX, double rotY)? on3dAngleChanged;
  final bool showOriginal;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final edits = showOriginal ? null : (overrideEdits ?? item.photoEdits);
    final scene = overrideScene3d ?? item.scene3d;
    final decodeW = (cacheWidth != null && cacheWidth! > 0) ? cacheWidth : null;
    Widget art;

    if (item.imageBytes != null) {
      art = Image.memory(
        item.imageBytes!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: decodeW,
        gaplessPlayback: true,
      );
    } else if (scene != null) {
      art = Scene3DView(
        config: scene,
        animate: animate3d,
        interactive: interactive3d,
        onAngleChanged: on3dAngleChanged,
      );
    } else if (item.procedural != null) {
      art = CustomPaint(
        painter: ProceduralWallpaperPainter(config: item.procedural!),
        child: const SizedBox.expand(),
      );
    } else {
      art = Image.asset(
        item.assetPath!,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: decodeW,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: item.palette,
              ),
            ),
          );
        },
      );
    }

    if (edits != null) {
      final totalAngle =
          (edits.quarterTurns * (math.pi / 2)) + (edits.tiltDegrees * (math.pi / 180));
      art = Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(edits.offsetX, edits.offsetY, 0, 1)
          ..scaleByDouble(
            edits.flipHorizontal ? -edits.scale : edits.scale,
            edits.flipVertical ? -edits.scale : edits.scale,
            1,
            1,
          )
          ..rotateZ(totalAngle),
        child: art,
      );

      art = ColorFiltered(
        colorFilter: ColorFilter.matrix(edits.buildColorMatrix()),
        child: art,
      );
    }

    final totalBlur = (edits?.blur ?? 0) + blurSigma;
    if (totalBlur > 0.1) {
      art = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: totalBlur, sigmaY: totalBlur),
        child: art,
      );
    }

    final totalDim = ((edits?.dim ?? 0) + dimOpacity).clamp(0.0, 0.78);
    final vignette = edits?.vignette ?? 0;
    final grain = edits?.grain ?? 0;
    final topScrim = edits?.topScrim ?? 0;
    final washOpacity = edits?.colorWashOpacity ?? 0;
    final washColor = edits?.colorWashColor ?? const Color(0xFF287C87);
    final frameStyle = edits?.frameStyle ?? WallpaperFrameStyle.none;
    final captionText = edits?.captionText.trim() ?? '';

    Widget layered = Stack(
      fit: StackFit.expand,
      children: [
        art,
        if (washOpacity > 0.01)
          IgnorePointer(
            child: ColoredBox(
              color: washColor.withValues(alpha: washOpacity.clamp(0.0, 0.58)),
            ),
          ),
        if (vignette > 0.01)
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.92,
                  stops: const [0.35, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: vignette.clamp(0.0, 0.85)),
                  ],
                ),
              ),
            ),
          ),
        if (topScrim > 0.01)
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    (edits?.useDarkInk == true ? Colors.white : Colors.black)
                        .withValues(alpha: topScrim.clamp(0.0, 0.65)),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        if (totalDim > 0.005)
          IgnorePointer(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: totalDim),
            ),
          ),
        if (grain > 0.01)
          IgnorePointer(
            child: CustomPaint(
              painter: _FilmGrainPainter(intensity: grain),
            ),
          ),
        if (captionText.isNotEmpty && edits != null)
          _CaptionOverlay(edits: edits, text: captionText),
      ],
    );

    if (frameStyle != WallpaperFrameStyle.none && edits != null) {
      layered = _FrameWrapper(edits: edits, child: layered);
    }

    return ClipRect(child: layered);
  }
}

class _CaptionOverlay extends StatelessWidget {
  const _CaptionOverlay({
    required this.edits,
    required this.text,
  });

  final PhotoEditSettings edits;
  final String text;

  @override
  Widget build(BuildContext context) {
    final displayText =
        edits.captionStyle == CaptionStyle.boldCaps ? text.toUpperCase() : text;
    final style = switch (edits.captionStyle) {
      CaptionStyle.cleanSans => TextStyle(
          color: edits.captionColor,
          fontSize: edits.captionSize,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.2,
          height: 1.2,
        ),
      CaptionStyle.editorialSerif => TextStyle(
          color: edits.captionColor,
          fontFamily: 'Georgia',
          fontSize: edits.captionSize,
          fontWeight: FontWeight.w400,
          fontStyle: FontStyle.italic,
          letterSpacing: 0.4,
          height: 1.25,
        ),
      CaptionStyle.boldCaps => TextStyle(
          color: edits.captionColor,
          fontSize: (edits.captionSize * 0.85).clamp(11, 30),
          fontWeight: FontWeight.w800,
          letterSpacing: 2.2,
          height: 1.2,
        ),
      CaptionStyle.mono => TextStyle(
          color: edits.captionColor,
          fontFamily: 'monospace',
          fontSize: (edits.captionSize * 0.82).clamp(10, 28),
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          height: 1.25,
        ),
    };

    final alignment = switch (edits.captionPosition) {
      CaptionPosition.top => const Alignment(0, -0.46),
      CaptionPosition.center => Alignment.center,
      CaptionPosition.lower => const Alignment(0, 0.34),
      CaptionPosition.bottom => const Alignment(0, 0.72),
    };

    final label = edits.captionBackdrop
        ? ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.36),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(displayText, textAlign: TextAlign.center, style: style),
              ),
            ),
          )
        : Text(
            displayText,
            textAlign: TextAlign.center,
            style: style.copyWith(
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.48),
                  blurRadius: 10,
                ),
              ],
            ),
          );

    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: label,
        ),
      ),
    );
  }
}

class _FrameWrapper extends StatelessWidget {
  const _FrameWrapper({
    required this.edits,
    required this.child,
  });

  final PhotoEditSettings edits;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pad = edits.frameThickness;
    final rad = edits.frameRadius;
    final bg = edits.frameColor;

    return switch (edits.frameStyle) {
      WallpaperFrameStyle.none => child,
      WallpaperFrameStyle.softBorder => Container(
          color: bg,
          padding: EdgeInsets.all(pad),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(rad),
            child: child,
          ),
        ),
      WallpaperFrameStyle.polaroid => Container(
          color: bg,
          padding: EdgeInsets.fromLTRB(pad, pad * 1.4, pad, pad * 3.6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular((rad * 0.4).clamp(2, 16)),
            child: child,
          ),
        ),
      WallpaperFrameStyle.editorial => Container(
          color: bg,
          padding: EdgeInsets.fromLTRB(pad * 1.2, pad * 2.0, pad * 1.2, pad * 2.0),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: bg.computeLuminance() > 0.5
                    ? Colors.black.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.42),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(6),
            child: child,
          ),
        ),
      WallpaperFrameStyle.cinema => Container(
          color: bg,
          padding: EdgeInsets.symmetric(vertical: pad * 4.5),
          child: child,
        ),
      WallpaperFrameStyle.floatingCard => Container(
          color: bg,
          padding: EdgeInsets.all(pad * 1.5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(rad),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(rad),
              child: child,
            ),
          ),
        ),
    };
  }
}

class _FilmGrainPainter extends CustomPainter {
  const _FilmGrainPainter({required this.intensity});

  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(1337);
    final light = Paint()..color = Colors.white.withValues(alpha: intensity * 0.25);
    final dark = Paint()..color = Colors.black.withValues(alpha: intensity * 0.22);
    final count = (size.width * size.height / 360).clamp(240, 1100).toInt();
    for (var i = 0; i < count; i++) {
      final p = Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height);
      canvas.drawRect(
        Rect.fromLTWH(p.dx, p.dy, 1.3, 1.3),
        i.isEven ? light : dark,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FilmGrainPainter oldDelegate) =>
      oldDelegate.intensity != intensity;
}
