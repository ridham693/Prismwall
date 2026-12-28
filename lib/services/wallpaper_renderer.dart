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
    Scene3DConfig? overrideScene3d,
    GlobalKey? boundaryKey,
  }) async {
    // Prefer exact snapshot of the preview boundary when available (captures
    // user photos, color grading, frames, captions, blur, dim, vignette, etc.).
    if (boundaryKey != null && extraBlur == 0 && extraDim == 0) {
      final snapped = await captureBoundary(boundaryKey);
      if (snapped != null) return snapped;
    }

    final scene = overrideScene3d ?? item.scene3d;
    if (scene != null) {
      return renderScene3d(
        scene,
        width: width,
        height: height,
        blurSigma: extraBlur,
        dimOpacity: extraDim,
      );
    }

    // Fast high-res procedural rasterization off-screen (zero network / zero APK bloat)
    if (item.procedural != null) {
      return renderProcedural(
        item.procedural!,
        width: width,
        height: height,
        blurSigma: extraBlur,
        dimOpacity: extraDim,
      );
    }

    // If a user photo or bundled asset needs extra blur/dim for Pair Mode,
    // decode and composite cleanly on a Canvas.
    if (item.imageBytes != null) {
      if (extraBlur == 0 && extraDim == 0) return item.imageBytes;
      return _compositeImageBytes(
        item.imageBytes!,
        width: width,
        height: height,
        blurSigma: extraBlur,
        dimOpacity: extraDim,
      );
    }

    if (item.assetPath != null) {
      final data = await rootBundle.load(item.assetPath!);
      final bytes = data.buffer.asUint8List();
      if (extraBlur == 0 && extraDim == 0) return bytes;
      return _compositeImageBytes(
        bytes,
        width: width,
        height: height,
        blurSigma: extraBlur,
        dimOpacity: extraDim,
      );
    }

    return null;
  }

  static Future<Uint8List?> captureBoundary(
    GlobalKey key, {
    double pixelRatio = 2.6,
  }) async {
    try {
      final renderObject = key.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) return null;
      final image = await renderObject.toImage(pixelRatio: pixelRatio);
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
  }) async {
    final recorder = ui.PictureRecorder();
    final size = Size(width.toDouble(), height.toDouble());
    final canvas = Canvas(recorder, Offset.zero & size);

    ProceduralWallpaperPainter(config: config).paint(canvas, size);

    if (dimOpacity > 0.005) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.black.withValues(alpha: dimOpacity.clamp(0.0, 0.72)),
      );
    }

    final picture = recorder.endRecording();
    ui.Image image = await picture.toImage(width, height);
    picture.dispose();

    if (blurSigma > 0.1) {
      final blurRec = ui.PictureRecorder();
      final blurCanvas = Canvas(blurRec, Offset.zero & size);
      blurCanvas.drawImage(
        image,
        Offset.zero,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: blurSigma * 2.0,
            sigmaY: blurSigma * 2.0,
          ),
      );
      image.dispose();
      final blurPic = blurRec.endRecording();
      image = await blurPic.toImage(width, height);
      blurPic.dispose();
    }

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
  }) async {
    final recorder = ui.PictureRecorder();
    final size = Size(width.toDouble(), height.toDouble());
    final canvas = Canvas(recorder, Offset.zero & size);

    Scene3DPainter(config: config).paint(canvas, size);

    if (dimOpacity > 0.005) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.black.withValues(alpha: dimOpacity.clamp(0.0, 0.72)),
      );
    }

    final picture = recorder.endRecording();
    ui.Image image = await picture.toImage(width, height);
    picture.dispose();

    if (blurSigma > 0.1) {
      final blurRec = ui.PictureRecorder();
      final blurCanvas = Canvas(blurRec, Offset.zero & size);
      blurCanvas.drawImage(
        image,
        Offset.zero,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: blurSigma * 2.0,
            sigmaY: blurSigma * 2.0,
          ),
      );
      image.dispose();
      final blurPic = blurRec.endRecording();
      image = await blurPic.toImage(width, height);
      blurPic.dispose();
    }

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

    final paint = Paint();
    if (blurSigma > 0.1) {
      paint.imageFilter = ui.ImageFilter.blur(
        sigmaX: blurSigma * 2.0,
        sigmaY: blurSigma * 2.0,
      );
    }
    canvas.drawImageRect(src, inputRect, outputRect, paint);
    src.dispose();

    if (dimOpacity > 0.005) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = Colors.black.withValues(alpha: dimOpacity.clamp(0.0, 0.72)),
      );
    }

    final pic = recorder.endRecording();
    final out = await pic.toImage(width, height);
    pic.dispose();
    final data = await out.toByteData(format: ui.ImageByteFormat.png);
    out.dispose();
    return data?.buffer.asUint8List();
  }
}
