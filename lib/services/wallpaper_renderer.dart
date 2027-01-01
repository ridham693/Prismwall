import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';
import '../widgets/procedural_wallpaper_painter.dart';
import '../widgets/scene_3d_painter.dart';

/// Renders any wallpaper (procedural, 3D scene, bundled asset, or customized widget
/// tree via RepaintBoundary) into PNG/JPEG bytes so native Android WallpaperManager
/// and MediaStore save the exact customized image.
class WallpaperRenderer {
  WallpaperRenderer._();

  static Future<Uint8List?> renderItemBytes(
    WallpaperItem item, {
    int width = 1080,
    int height = 1920,
    double extraBlur = 0,
    double extraDim = 0,
    PhotoEditSettings? overrideEdits,
    Scene3DConfig? overrideScene3d,
    GlobalKey? boundaryKey,
  }) async {
    final edits = overrideEdits ?? item.photoEdits;
    final hasExtraAdjust = extraBlur > 0.05 || extraDim > 0.005;

    // Prefer exact snapshot of the preview boundary when no extra pair blur/dim
    // is needed (captures frames, captions, color grading, 3D scene, etc.).
    if (boundaryKey != null && !hasExtraAdjust) {
      final snapped = await captureBoundary(boundaryKey, pixelRatio: 2.0);
      if (snapped != null) return snapped;
    }

    final scene = overrideScene3d ?? item.scene3d;
    if (scene != null) {
      return renderScene3d(
        scene,
        width: width,
        height: height,
        blurSigma: (edits?.blur ?? 0) + extraBlur,
        dimOpacity: (edits?.dim ?? 0) + extraDim,
        vignette: edits?.vignette ?? 0,
      );
    }

    // Fast high-res procedural rasterization off-screen (zero network / zero APK bloat)
    if (item.procedural != null) {
      return renderProcedural(
        item.procedural!,
        width: width,
        height: height,
        blurSigma: (edits?.blur ?? 0) + extraBlur,
        dimOpacity: (edits?.dim ?? 0) + extraDim,
        edits: edits,
      );
    }

    // Composite user photos or bundled assets cleanly with edits + extra blur/dim.
    if (item.imageBytes != null) {
      if (!hasExtraAdjust && edits == null) return item.imageBytes;
      return _compositeImageBytes(
        item.imageBytes!,
        width: width,
        height: height,
        blurSigma: (edits?.blur ?? 0) + extraBlur,
        dimOpacity: (edits?.dim ?? 0) + extraDim,
        edits: edits,
      );
    }

    if (item.assetPath != null) {
      final data = await rootBundle.load(item.assetPath!);
      final bytes = data.buffer.asUint8List();
      if (!hasExtraAdjust && edits == null) return bytes;
      return _compositeImageBytes(
        bytes,
        width: width,
        height: height,
        blurSigma: (edits?.blur ?? 0) + extraBlur,
        dimOpacity: (edits?.dim ?? 0) + extraDim,
        edits: edits,
      );
    }

    return null;
  }

  static Future<Uint8List?> captureBoundary(
    GlobalKey key, {
    double pixelRatio = 2.0,
  }) async {
    try {
      final renderObject = key.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) return null;
      final image = await renderObject.toImage(pixelRatio: pixelRatio.clamp(1.0, 2.2));
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List?> renderProcedural(
    ProceduralWallpaperConfig config, {
    int width = 1080,
    int height = 1920,
    double blurSigma = 0,
    double dimOpacity = 0,
    PhotoEditSettings? edits,
  }) async {
    final recorder = ui.PictureRecorder();
    final size = Size(width.toDouble(), height.toDouble());
    final canvas = Canvas(recorder, Offset.zero & size);

    final hasColorMatrix = edits != null &&
        (edits.brightness != 0 ||
            edits.exposure != 0 ||
            edits.contrast != 1.0 ||
            edits.saturation != 1.0 ||
            edits.warmth != 0 ||
            edits.tint != 0 ||
            edits.fade != 0);
    if (hasColorMatrix) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..colorFilter = ColorFilter.matrix(edits.buildColorMatrix()),
      );
    }

    ProceduralWallpaperPainter(config: config).paint(canvas, size);

    if (hasColorMatrix) {
      canvas.restore();
    }

    _drawPostOverlays(
      canvas,
      size,
      edits: edits,
      dimOpacity: dimOpacity,
      vignette: edits?.vignette ?? 0,
    );

    final picture = recorder.endRecording();
    ui.Image image = await picture.toImage(width, height);
    picture.dispose();

    image = await _applyBlurIfNeeded(image, size, width, height, blurSigma);

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData?.buffer.asUint8List();
  }

  static Future<Uint8List?> renderScene3d(
    Scene3DConfig config, {
    int width = 1080,
    int height = 1920,
    double blurSigma = 0,
    double dimOpacity = 0,
    double vignette = 0,
  }) async {
    final recorder = ui.PictureRecorder();
    final size = Size(width.toDouble(), height.toDouble());
    final canvas = Canvas(recorder, Offset.zero & size);

    Scene3DPainter(config: config).paint(canvas, size);

    _drawPostOverlays(
      canvas,
      size,
      dimOpacity: dimOpacity,
      vignette: vignette,
    );

    final picture = recorder.endRecording();
    ui.Image image = await picture.toImage(width, height);
    picture.dispose();

    image = await _applyBlurIfNeeded(image, size, width, height, blurSigma);

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return byteData?.buffer.asUint8List();
  }

  static Future<Uint8List?> _compositeImageBytes(
    Uint8List sourceBytes, {
    required int width,
    required int height,
    required double blurSigma,
    required double dimOpacity,
    PhotoEditSettings? edits,
  }) async {
    final codec = await ui.instantiateImageCodec(
      sourceBytes,
      targetWidth: width,
      targetHeight: height,
    );
    final frame = await codec.getNextFrame();
    final src = frame.image;
    final recorder = ui.PictureRecorder();
    final size = Size(width.toDouble(), height.toDouble());
    final canvas = Canvas(recorder, Offset.zero & size);

    final srcSize = Size(src.width.toDouble(), src.height.toDouble());
    final fitted = applyBoxFit(BoxFit.cover, srcSize, size);
    final inputRect = Alignment.center.inscribe(fitted.source, Offset.zero & srcSize);
    final outputRect = Alignment.center.inscribe(fitted.destination, Offset.zero & size);

    final paint = Paint()..filterQuality = FilterQuality.high;
    if (edits != null) {
      paint.colorFilter = ColorFilter.matrix(edits.buildColorMatrix());
    }
    if (blurSigma > 0.1) {
      paint.imageFilter = ui.ImageFilter.blur(
        sigmaX: blurSigma * 2.0,
        sigmaY: blurSigma * 2.0,
      );
    }

    canvas.save();
    if (edits != null) {
      final center = size.center(Offset.zero);
      canvas.translate(
        center.dx + edits.offsetX * (size.width / 390.0),
        center.dy + edits.offsetY * (size.height / 844.0),
      );
      if (edits.quarterTurns != 0) {
        canvas.rotate(edits.quarterTurns * 1.5707963267948966);
      }
      if (edits.tiltDegrees != 0) {
        canvas.rotate(edits.tiltDegrees * 0.017453292519943295);
      }
      final sx = (edits.flipHorizontal ? -1.0 : 1.0) * edits.scale;
      final sy = (edits.flipVertical ? -1.0 : 1.0) * edits.scale;
      canvas.scale(sx, sy);
      canvas.translate(-center.dx, -center.dy);
    }
    canvas.drawImageRect(src, inputRect, outputRect, paint);
    canvas.restore();
    src.dispose();

    _drawPostOverlays(
      canvas,
      size,
      edits: edits,
      dimOpacity: dimOpacity,
      vignette: edits?.vignette ?? 0,
    );

    final pic = recorder.endRecording();
    final out = await pic.toImage(width, height);
    pic.dispose();
    final data = await out.toByteData(format: ui.ImageByteFormat.png);
    out.dispose();
    return data?.buffer.asUint8List();
  }

  static void _drawPostOverlays(
    Canvas canvas,
    Size size, {
    PhotoEditSettings? edits,
    double dimOpacity = 0,
    double vignette = 0,
  }) {
    final rect = Offset.zero & size;
    if (edits != null && edits.colorWashOpacity > 0.005) {
      canvas.drawRect(
        rect,
        Paint()
          ..color = edits.colorWashColor.withValues(
            alpha: edits.colorWashOpacity.clamp(0.0, 0.55),
          )
          ..blendMode = BlendMode.softLight,
      );
    }
    if (edits != null && edits.topScrim > 0.005) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, size.height * 0.42),
            [
              Colors.black.withValues(alpha: edits.topScrim.clamp(0.0, 0.65)),
              Colors.transparent,
            ],
          ),
      );
    }
    if (vignette > 0.005) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
            size.center(Offset.zero),
            size.longestSide * 0.65,
            [
              Colors.transparent,
              Colors.black.withValues(alpha: vignette.clamp(0.0, 0.82)),
            ],
            const [0.45, 1.0],
          ),
      );
    }
    if (dimOpacity > 0.005) {
      canvas.drawRect(
        rect,
        Paint()..color = Colors.black.withValues(alpha: dimOpacity.clamp(0.0, 0.72)),
      );
    }
  }

  static Future<ui.Image> _applyBlurIfNeeded(
    ui.Image source,
    Size size,
    int width,
    int height,
    double blurSigma,
  ) async {
    if (blurSigma <= 0.1) return source;
    final blurRec = ui.PictureRecorder();
    final blurCanvas = Canvas(blurRec, Offset.zero & size);
    blurCanvas.drawImage(
      source,
      Offset.zero,
      Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: blurSigma * 2.0,
          sigmaY: blurSigma * 2.0,
        ),
    );
    source.dispose();
    final blurPic = blurRec.endRecording();
    final blurred = await blurPic.toImage(width, height);
    blurPic.dispose();
    return blurred;
  }
}
