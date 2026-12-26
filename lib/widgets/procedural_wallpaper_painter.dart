import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';

class ProceduralWallpaperPainter extends CustomPainter {
  const ProceduralWallpaperPainter({required this.config});

  final ProceduralWallpaperConfig config;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final palette = config.colors;
    final c0 = palette[0];
    final c1 = palette.length > 1 ? palette[1] : palette[0];
    final c2 = palette.length > 2 ? palette[2] : c1;
    final c3 = palette.length > 3 ? palette[3] : c2;
    final rng = math.Random(config.seed);

    switch (config.pattern) {
      case ProceduralPattern.meshAura:
        _paintMeshAura(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.topoContour:
        _paintTopoContour(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.prismHorizon:
        _paintPrismHorizon(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.minimalArch:
        _paintMinimalArch(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.silkWaves:
        _paintSilkWaves(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.auroraCurtain:
        _paintAuroraCurtain(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.prismBeams:
        _paintPrismBeams(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.starfield:
        _paintStarfield(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.botanicalLeaf:
        _paintBotanicalLeaf(canvas, size, c0, c1, c2, c3, rng);
      case ProceduralPattern.paperCollage:
        _paintPaperCollage(canvas, size, c0, c1, c2, c3, rng);
    }

    if (config.grain > 0.01) {
      _paintSubtleGrain(canvas, size, config.grain, config.seed);
    }
  }

  void _paintMeshAura(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c0, Color.lerp(c0, c1, 0.55)!],
        ).createShader(Offset.zero & size),
    );

    final blobs = [
      (
        Offset(size.width * (0.15 + rng.nextDouble() * 0.7),
            size.height * (0.45 + rng.nextDouble() * 0.28)),
        size.width * (0.85 + rng.nextDouble() * 0.25),
        c1.withValues(alpha: 0.8),
      ),
      (
        Offset(size.width * (0.15 + rng.nextDouble() * 0.7),
            size.height * (0.58 + rng.nextDouble() * 0.28)),
        size.width * (0.78 + rng.nextDouble() * 0.2),
        c2.withValues(alpha: 0.72),
      ),
      (
        Offset(size.width * (0.2 + rng.nextDouble() * 0.6),
            size.height * (0.7 + rng.nextDouble() * 0.22)),
        size.width * 0.68,
        c3.withValues(alpha: 0.36),
      ),
    ];

    for (final (center, radius, color) in blobs) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  void _paintTopoContour(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c0, Color.lerp(c0, c1, 0.45)!],
        ).createShader(Offset.zero & size),
    );

    final phase = rng.nextDouble() * math.pi * 2;
    const lineCount = 16;
    for (var i = 0; i < lineCount; i++) {
      final t = i / (lineCount - 1);
      final baseY = size.height * (0.34 + t * 0.66);
      final amp1 = 16 + t * 34;
      final amp2 = 8 + (1 - t) * 18;
      final path = Path();
      for (var x = -16.0; x <= size.width + 16; x += 14) {
        final nx = x / size.width;
        final y = baseY +
            math.sin(nx * math.pi * 2.1 + phase + t * 1.4) * amp1 +
            math.cos(nx * math.pi * 4.2 - phase * 0.6 + t * 2.2) * amp2;
        if (x == -16.0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      final strokeColor = Color.lerp(c2, c3, t)!.withValues(alpha: 0.2 + t * 0.3);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1 + (i % 4 == 0 ? 0.9 : 0)
          ..color = strokeColor,
      );
    }
  }

  void _paintPrismHorizon(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    final horizonY = size.height * (0.56 + (rng.nextDouble() - 0.5) * 0.12);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.56, 0.62, 1.0],
          colors: [c0, Color.lerp(c0, c1, 0.65)!, c2, c0],
        ).createShader(Offset.zero & size),
    );

    final sunCenter = Offset(size.width * (0.3 + rng.nextDouble() * 0.4), horizonY);
    final sunRadius = size.width * (0.2 + rng.nextDouble() * 0.08);

    canvas.drawCircle(
      sunCenter,
      sunRadius * 1.75,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c3.withValues(alpha: 0.48),
            c2.withValues(alpha: 0.16),
            c2.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius * 1.75)),
    );

    canvas.drawCircle(
      sunCenter,
      sunRadius,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c3, c2],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius)),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c1.withValues(alpha: 0.88), c0.withValues(alpha: 0.96)],
        ).createShader(Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY)),
    );

    for (var i = 0; i < 6; i++) {
      final y = horizonY + 10 + i * (size.height * 0.044);
      final w = size.width * (0.56 - i * 0.07);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(sunCenter.dx, y), width: w, height: 2.2),
          const Radius.circular(2),
        ),
        Paint()..color = c3.withValues(alpha: 0.34 - i * 0.045),
      );
    }
  }

  void _paintMinimalArch(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(Offset.zero & size, Paint()..color = c0);

    final archWidth = size.width * (0.56 + rng.nextDouble() * 0.14);
    final archHeight = size.height * 0.56;
    final left = (size.width - archWidth) / 2 + (rng.nextDouble() - 0.5) * 18;
    final top = size.height * (0.35 + rng.nextDouble() * 0.06);

    final archRect = Rect.fromLTWH(left, top, archWidth, archHeight);
    final archPath = Path()
      ..moveTo(archRect.left, size.height)
      ..lineTo(archRect.left, archRect.top + archWidth / 2)
      ..arcToPoint(
        Offset(archRect.right, archRect.top + archWidth / 2),
        radius: Radius.circular(archWidth / 2),
      )
      ..lineTo(archRect.right, size.height)
      ..close();

    canvas.drawPath(
      archPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c1, Color.lerp(c1, c2, 0.45)!],
        ).createShader(archRect),
    );

    final innerCenter = Offset(archRect.center.dx, archRect.top + archWidth * 0.52);
    canvas.drawCircle(innerCenter, archWidth * 0.25, Paint()..color = c2.withValues(alpha: 0.9));

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.79, size.width, size.height * 0.085),
      Paint()..color = c3.withValues(alpha: 0.28),
    );
  }

  void _paintSilkWaves(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c0, Color.lerp(c0, c1, 0.35)!],
        ).createShader(Offset.zero & size),
    );

    final layers = 5;
    final phase = rng.nextDouble() * math.pi * 2;
    for (var i = 0; i < layers; i++) {
      final t = i / (layers - 1);
      final baseY = size.height * (0.42 + t * 0.44);
      final path = Path()..moveTo(0, size.height);
      path.lineTo(0, baseY);
      for (var x = 0.0; x <= size.width; x += 14) {
        final nx = x / size.width;
        final wave = math.sin(nx * math.pi * (1.2 + (i % 2) * 0.5) + phase + i * 1.1) *
            (22 + i * 8);
        path.lineTo(x, baseY + wave);
      }
      path.lineTo(size.width, size.height);
      path.close();

      final color = Color.lerp(c1, i.isEven ? c2 : c3, t * 0.8)!;
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.82),
              Color.lerp(color, c0, 0.55)!.withValues(alpha: 0.96),
            ],
          ).createShader(Rect.fromLTWH(0, baseY - 40, size.width, size.height - baseY + 40)),
      );
    }
  }

  void _paintAuroraCurtain(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(Offset.zero & size, Paint()..color = c0);
    final bands = 4;
    for (var i = 0; i < bands; i++) {
      final cx = size.width * (0.12 + rng.nextDouble() * 0.76);
      final w = size.width * (0.36 + rng.nextDouble() * 0.28);
      final topY = size.height * (0.22 + rng.nextDouble() * 0.24);
      final rect = Rect.fromLTWH(cx - w / 2, topY, w, size.height - topY);
      final tint = i == 0 ? c1 : (i == 1 ? c2 : c3);
      canvas.drawOval(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tint.withValues(alpha: 0),
              tint.withValues(alpha: 0.44),
              tint.withValues(alpha: 0.14),
              tint.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.35, 0.75, 1.0],
          ).createShader(rect),
      );
    }
  }

  void _paintPrismBeams(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(Offset.zero & size, Paint()..color = c0);
    final origin = Offset(
      size.width * (0.25 + rng.nextDouble() * 0.5),
      size.height * (0.58 + rng.nextDouble() * 0.16),
    );
    final beamColors = [c1, c2, c3];
    for (var i = 0; i < 3; i++) {
      final spread = (i - 1) * (size.height * 0.14);
      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(size.width, origin.dy + spread - 18)
        ..lineTo(size.width, origin.dy + spread + 18)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            colors: [
              beamColors[i].withValues(alpha: 0.78),
              beamColors[i].withValues(alpha: 0.04),
            ],
          ).createShader(Rect.fromLTWH(origin.dx, 0, size.width - origin.dx, size.height)),
      );
    }

    // Minimal triangle prism silhouette
    final r = size.width * 0.18;
    final tri = Path()
      ..moveTo(origin.dx, origin.dy - r)
      ..lineTo(origin.dx + r * 0.9, origin.dy + r * 0.65)
      ..lineTo(origin.dx - r * 0.9, origin.dy + r * 0.65)
      ..close();
    canvas.drawPath(tri, Paint()..color = Colors.white.withValues(alpha: 0.08));
    canvas.drawPath(
      tri,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = c3.withValues(alpha: 0.68),
    );
  }

  void _paintStarfield(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c0, Color.lerp(c0, c1, 0.7)!, Color.lerp(c1, c2, 0.35)!],
        ).createShader(Offset.zero & size),
    );

    // Subtle stars
    for (var i = 0; i < 65; i++) {
      final p = Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height * 0.72);
      final rad = 0.6 + rng.nextDouble() * 1.4;
      canvas.drawCircle(
        p,
        rad,
        Paint()..color = c3.withValues(alpha: 0.25 + rng.nextDouble() * 0.65),
      );
    }

    // Crescent moon
    final moonPos = Offset(size.width * (0.28 + rng.nextDouble() * 0.44), size.height * 0.42);
    final mr = size.width * 0.095;
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawCircle(moonPos, mr, Paint()..color = c3.withValues(alpha: 0.92));
    canvas.drawCircle(
      moonPos.translate(mr * 0.38, -mr * 0.16),
      mr * 0.88,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    // Distant ridge
    final ridge = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.76)
      ..quadraticBezierTo(size.width * 0.32, size.height * 0.68, size.width * 0.58, size.height * 0.77)
      ..quadraticBezierTo(size.width * 0.82, size.height * 0.71, size.width, size.height * 0.79)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(ridge, Paint()..color = Color.lerp(c0, Colors.black, 0.45)!);
  }

  void _paintBotanicalLeaf(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c0, Color.lerp(c0, c1, 0.4)!],
        ).createShader(Offset.zero & size),
    );

    final stems = 3 + rng.nextInt(2);
    for (var s = 0; s < stems; s++) {
      final startX = size.width * (0.18 + s * 0.28 + (rng.nextDouble() - 0.5) * 0.08);
      final topY = size.height * (0.42 + rng.nextDouble() * 0.22);
      final stemColor = (s.isEven ? c2 : c1).withValues(alpha: 0.45 + s * 0.1);
      canvas.drawLine(
        Offset(startX, size.height),
        Offset(startX + (s.isEven ? 18 : -18), topY),
        Paint()
          ..color = stemColor
          ..strokeWidth = 2.0,
      );

      for (var l = 0; l < 6; l++) {
        final t = l / 5;
        final ly = size.height * 0.92 - t * (size.height * 0.92 - topY);
        final lx = startX + t * (s.isEven ? 18 : -18);
        final side = l.isEven ? 1.0 : -1.0;
        final leaf = Path()
          ..moveTo(lx, ly)
          ..quadraticBezierTo(lx + side * 34, ly - 16, lx + side * 42, ly - 32)
          ..quadraticBezierTo(lx + side * 14, ly - 24, lx, ly)
          ..close();
        canvas.drawPath(leaf, Paint()..color = stemColor);
      }
    }
  }

  void _paintPaperCollage(
    Canvas canvas,
    Size size,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
    math.Random rng,
  ) {
    canvas.drawRect(Offset.zero & size, Paint()..color = c0);
    final colors = [c1, c2, c3];
    for (var i = 0; i < 4; i++) {
      final w = size.width * (0.42 + rng.nextDouble() * 0.45);
      final h = size.height * (0.18 + rng.nextDouble() * 0.22);
      final x = rng.nextDouble() * (size.width - w * 0.5);
      final y = size.height * (0.38 + i * 0.12 + (rng.nextDouble() - 0.5) * 0.05);
      final rect = Rect.fromLTWH(x, y, w, h);
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate((rng.nextDouble() - 0.5) * 0.24);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          Radius.circular(i.isEven ? h / 2 : 12),
        ),
        Paint()..color = colors[i % colors.length].withValues(alpha: 0.72),
      );
      canvas.restore();
    }
  }

  void _paintSubtleGrain(Canvas canvas, Size size, double grain, int seed) {
    final rng = math.Random(seed + 7919);
    final paint = Paint()..color = Colors.white.withValues(alpha: grain * 0.2);
    final darkPaint = Paint()..color = Colors.black.withValues(alpha: grain * 0.14);
    const count = 260;
    for (var i = 0; i < count; i++) {
      final p = Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height);
      canvas.drawRect(Rect.fromLTWH(p.dx, p.dy, 1.2, 1.2), i.isEven ? paint : darkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ProceduralWallpaperPainter oldDelegate) {
    return oldDelegate.config.pattern != config.pattern ||
        oldDelegate.config.seed != config.seed ||
        oldDelegate.config.grain != config.grain ||
        oldDelegate.config.colors != config.colors;
  }
}
