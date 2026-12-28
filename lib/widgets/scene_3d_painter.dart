import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/wallpaper_item.dart';

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  _Vec3 operator +(_Vec3 o) => _Vec3(x + o.x, y + o.y, z + o.z);
  _Vec3 operator -(_Vec3 o) => _Vec3(x - o.x, y - o.y, z - o.z);
  _Vec3 operator *(double s) => _Vec3(x * s, y * s, z * s);

  _Vec3 rotate(double rx, double ry, double rz) {
    // Rotate X
    final cx = math.cos(rx), sx = math.sin(rx);
    final y1 = y * cx - z * sx;
    final z1 = y * sx + z * cx;
    // Rotate Y
    final cy = math.cos(ry), sy = math.sin(ry);
    final x2 = x * cy + z1 * sy;
    final z2 = -x * sy + z1 * cy;
    // Rotate Z
    final cz = math.cos(rz), sz = math.sin(rz);
    final x3 = x2 * cz - y1 * sz;
    final y3 = x2 * sz + y1 * cz;
    return _Vec3(x3, y3, z2);
  }

  _Vec3 cross(_Vec3 o) => _Vec3(
        y * o.z - z * o.y,
        z * o.x - x * o.z,
        x * o.y - y * o.x,
      );

  double dot(_Vec3 o) => x * o.x + y * o.y + z * o.z;

  _Vec3 normalized() {
    final len = math.sqrt(x * x + y * y + z * z);
    if (len < 1e-6) return const _Vec3(0, 0, 1);
    return _Vec3(x / len, y / len, z / len);
  }
}

/// Real perspective-projected 3D wallpaper painter with depth-sorted faces,
/// directional lighting, glowing wireframe edges, and 6 distinct 3D scenes.
class Scene3DPainter extends CustomPainter {
  const Scene3DPainter({
    required this.config,
    this.time = 0.0,
  });

  final Scene3DConfig config;
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final palette = config.colors;
    final c0 = palette[0];
    final c1 = palette.length > 1 ? palette[1] : palette[0];
    final c2 = palette.length > 2 ? palette[2] : c1;
    final c3 = palette.length > 3 ? palette[3] : c2;

    final bgRect = Offset.zero & size;
    // Deep atmospheric backdrop with centered radial illumination
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(c0, Colors.black, 0.25)!,
            c0,
            Color.lerp(c0, c1, 0.36)!,
          ],
        ).createShader(bgRect),
    );

    final center = Offset(size.width * 0.5, size.height * 0.56);
    final baseUnit = math.min(size.width, size.height) * 0.36 * config.zoom;
    final focal = 3.2 / config.depth.clamp(0.45, 1.8);

    // Backlight halo behind the 3D subject
    if (config.glow > 0.02) {
      canvas.drawCircle(
        center,
        baseUnit * (1.6 + config.glow * 0.6),
        Paint()
          ..shader = RadialGradient(
            colors: [
              c2.withValues(alpha: 0.32 * config.glow),
              c1.withValues(alpha: 0.14 * config.glow),
              Colors.transparent,
            ],
            stops: const [0.0, 0.48, 1.0],
          ).createShader(
            Rect.fromCircle(
              center: center,
              radius: baseUnit * (1.6 + config.glow * 0.6),
            ),
          ),
      );
    }

    // Subtle parallax stars
    if (config.starDensity > 0.02) {
      _paintStars(canvas, size, c3, config.starDensity, config.rotY * 0.2 + time * 0.04);
    }

    final rx = config.rotX + (config.autoOrbit ? math.sin(time * 0.7) * 0.18 : 0.0);
    final ry = config.rotY + (config.autoOrbit ? time * 0.65 : 0.0);
    final rz = config.rotZ;

    switch (config.type) {
      case Scene3DType.cubeMatrix:
        _paintCubeMatrix(canvas, center, baseUnit, focal, rx, ry, rz, c0, c1, c2, c3);
      case Scene3DType.wireGlobe:
        _paintWireGlobe(canvas, center, baseUnit, focal, rx, ry, rz, c0, c1, c2, c3);
      case Scene3DType.cyberGrid:
        _paintCyberGrid(canvas, size, center, baseUnit, focal, rx, ry, c0, c1, c2, c3);
      case Scene3DType.prismRings:
        _paintPrismRings(canvas, center, baseUnit, focal, rx, ry, rz, c0, c1, c2, c3);
      case Scene3DType.crystalPoly:
        _paintCrystalPoly(canvas, center, baseUnit, focal, rx, ry, rz, c0, c1, c2, c3);
      case Scene3DType.hyperTunnel:
        _paintHyperTunnel(canvas, center, baseUnit, focal, rx, ry, c0, c1, c2, c3);
    }
  }

  Offset _project(_Vec3 v, Offset center, double unit, double focal) {
    final denom = (focal + v.z).clamp(0.4, 20.0);
    final scale = (focal / denom) * unit;
    return Offset(center.dx + v.x * scale, center.dy + v.y * scale);
  }

  void _paintStars(Canvas canvas, Size size, Color tint, double density, double drift) {
    final rng = math.Random(9001);
    final count = (120 * density).round();
    for (var i = 0; i < count; i++) {
      final bx = (rng.nextDouble() + drift * (0.2 + (i % 5) * 0.08)) % 1.0;
      final by = rng.nextDouble();
      final r = 0.6 + rng.nextDouble() * 1.4;
      canvas.drawCircle(
        Offset(bx * size.width, by * size.height),
        r,
        Paint()..color = tint.withValues(alpha: 0.18 + rng.nextDouble() * 0.5),
      );
    }
  }

  void _drawPolyFace(
    Canvas canvas,
    List<_Vec3> worldPts,
    Offset center,
    double unit,
    double focal,
    Color baseColor,
    Color edgeColor,
    Color highlightColor,
    double depthBias,
  ) {
    final lightDir = const _Vec3(-0.45, -0.65, -0.6).normalized();
    final e1 = worldPts[1] - worldPts[0];
    final e2 = worldPts[2] - worldPts[0];
    final normal = e1.cross(e2).normalized();
    final diff = normal.dot(lightDir).abs().clamp(0.0, 1.0);

    final path = Path();
    for (var i = 0; i < worldPts.length; i++) {
      final p = _project(worldPts[i], center, unit, focal);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();

    switch (config.renderMode) {
      case Scene3DRenderMode.shaded:
        final shaded = Color.lerp(
          Color.lerp(baseColor, Colors.black, 0.45)!,
          highlightColor,
          diff * 0.72,
        )!;
        canvas.drawPath(path, Paint()..color = shaded.withValues(alpha: 0.96));
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = edgeColor.withValues(alpha: 0.48 + config.glow * 0.25),
        );
      case Scene3DRenderMode.wireframe:
        if (config.glow > 0.12) {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4.0 * config.glow)
              ..color = edgeColor.withValues(alpha: 0.42 * config.glow),
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.35
            ..color = Color.lerp(edgeColor, highlightColor, diff * 0.5)!
                .withValues(alpha: 0.9),
        );
      case Scene3DRenderMode.glass:
        final glassFill = Color.lerp(baseColor, highlightColor, diff * 0.6)!
            .withValues(alpha: 0.18 + diff * 0.22);
        canvas.drawPath(path, Paint()..color = glassFill);
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.25
            ..color = highlightColor.withValues(alpha: 0.55 + diff * 0.35),
        );
    }
  }

  List<({List<_Vec3> pts, double z, Color base, Color edge, Color hi})> _buildCubeFaces(
    _Vec3 offset,
    double half,
    double rx,
    double ry,
    double rz,
    Color base,
    Color edge,
    Color hi,
  ) {
    final verts = [
      _Vec3(-half, -half, -half),
      _Vec3(half, -half, -half),
      _Vec3(half, half, -half),
      _Vec3(-half, half, -half),
      _Vec3(-half, -half, half),
      _Vec3(half, -half, half),
      _Vec3(half, half, half),
      _Vec3(-half, half, half),
    ].map((v) => v.rotate(rx, ry, rz) + offset).toList();

    const indices = [
      [0, 1, 2, 3],
      [4, 5, 6, 7],
      [0, 1, 5, 4],
      [2, 3, 7, 6],
      [0, 3, 7, 4],
      [1, 2, 6, 5],
    ];

    return [
      for (final f in indices)
        (
          pts: [verts[f[0]], verts[f[1]], verts[f[2]], verts[f[3]]],
          z: (verts[f[0]].z + verts[f[1]].z + verts[f[2]].z + verts[f[3]].z) / 4,
          base: base,
          edge: edge,
          hi: hi,
        ),
    ];
  }

  void _paintCubeMatrix(
    Canvas canvas,
    Offset center,
    double unit,
    double focal,
    double rx,
    double ry,
    double rz,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
  ) {
    final faces = <({List<_Vec3> pts, double z, Color base, Color edge, Color hi})>[];
    final specs = [
      (const _Vec3(0, 0, 0), 0.50, 0.0, c1, c2, c3),
      (const _Vec3(-0.92, -0.78, 0.45), 0.24, 0.5, c2, c3, Colors.white),
      (const _Vec3(0.88, -0.52, -0.35), 0.20, -0.6, c1, c3, c2),
      (const _Vec3(-0.78, 0.86, -0.25), 0.22, 0.8, c2, c1, c3),
      (const _Vec3(0.86, 0.72, 0.48), 0.27, -0.4, c1, c2, c3),
    ];

    for (var i = 0; i < specs.length; i++) {
      final (pos, half, spin, b, e, h) = specs[i];
      final bob = config.autoOrbit ? math.sin(time * 1.1 + i * 1.4) * 0.08 : 0.0;
      final worldPos = (pos + _Vec3(0, bob, 0)).rotate(rx * 0.4, ry * 0.5, rz * 0.2);
      faces.addAll(_buildCubeFaces(
        worldPos,
        half,
        rx + spin,
        ry + spin * 1.2,
        rz + spin * 0.4,
        b,
        e,
        h,
      ));
    }

    faces.sort((a, b) => b.z.compareTo(a.z));
    for (final f in faces) {
      _drawPolyFace(canvas, f.pts, center, unit, focal, f.base, f.edge, f.hi, f.z);
    }
  }

  void _paintWireGlobe(
    Canvas canvas,
    Offset center,
    double unit,
    double focal,
    double rx,
    double ry,
    double rz,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
  ) {
    final radius = 0.88;
    // Translucent core sphere
    final screenR = radius * unit;
    if (config.renderMode != Scene3DRenderMode.wireframe) {
      canvas.drawCircle(
        center,
        screenR,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.32, -0.36),
            colors: [
              c3.withValues(alpha: config.renderMode == Scene3DRenderMode.glass ? 0.28 : 0.42),
              c1.withValues(alpha: config.renderMode == Scene3DRenderMode.glass ? 0.14 : 0.72),
              Color.lerp(c0, Colors.black, 0.55)!.withValues(alpha: 0.92),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: screenR)),
      );
    }

    // Latitude rings
    const latCount = 7;
    const segs = 36;
    for (var i = 1; i < latCount; i++) {
      final phi = (i / latCount) * math.pi - math.pi / 2;
      final r = math.cos(phi) * radius;
      final y = math.sin(phi) * radius;
      _drawRing(canvas, center, unit, focal, rx, ry, rz, r, y, segs, c2, c3);
    }

    // Longitude meridians
    const lonCount = 10;
    for (var i = 0; i < lonCount; i++) {
      final theta = (i / lonCount) * math.pi * 2;
      final path = Path();
      double avgZ = 0;
      for (var s = 0; s <= segs; s++) {
        final phi = (s / segs) * math.pi * 2;
        final pt = _Vec3(
          radius * math.cos(phi) * math.cos(theta),
          radius * math.sin(phi),
          radius * math.cos(phi) * math.sin(theta),
        ).rotate(rx, ry, rz);
        avgZ += pt.z;
        final p = _project(pt, center, unit, focal);
        if (s == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      avgZ /= segs + 1;
      final front = ((1 - avgZ) * 0.5).clamp(0.18, 0.95);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0 + front * 0.5
          ..color = Color.lerp(c1, c3, front)!.withValues(alpha: front * 0.72),
      );
    }

    // Tilted satellite orbit ring
    final orbitPath = Path();
    for (var s = 0; s <= 48; s++) {
      final a = (s / 48) * math.pi * 2;
      final pt = _Vec3(math.cos(a) * 1.24, math.sin(a) * 0.14, math.sin(a) * 1.24)
          .rotate(rx + 0.35, ry * 0.6, 0.25);
      final p = _project(pt, center, unit, focal);
      if (s == 0) {
        orbitPath.moveTo(p.dx, p.dy);
      } else {
        orbitPath.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      orbitPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = c3.withValues(alpha: 0.75),
    );
  }

  void _drawRing(
    Canvas canvas,
    Offset center,
    double unit,
    double focal,
    double rx,
    double ry,
    double rz,
    double r,
    double y,
    int segs,
    Color c2,
    Color c3,
  ) {
    final path = Path();
    for (var s = 0; s <= segs; s++) {
      final theta = (s / segs) * math.pi * 2;
      final pt = _Vec3(math.cos(theta) * r, y, math.sin(theta) * r).rotate(rx, ry, rz);
      final p = _project(pt, center, unit, focal);
      if (s == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = Color.lerp(c2, c3, 0.45)!.withValues(alpha: 0.62),
    );
  }

  void _paintCyberGrid(
    Canvas canvas,
    Size size,
    Offset center,
    double unit,
    double focal,
    double rx,
    double ry,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
  ) {
    final horizonY = size.height * (0.50 + (rx - 0.35).clamp(-0.2, 0.2) * 0.25);

    // Glowing horizon sun portal
    final sunCenter = Offset(size.width * 0.5 + math.sin(ry) * 18, horizonY - unit * 0.16);
    final sunR = unit * 0.68;
    canvas.drawCircle(
      sunCenter,
      sunR * 1.55,
      Paint()
        ..shader = RadialGradient(
          colors: [
            c3.withValues(alpha: 0.58 * (0.4 + config.glow * 0.6)),
            c2.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunR * 1.55)),
    );
    canvas.drawCircle(
      sunCenter,
      sunR,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c3, c2, c1],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunR)),
    );

    // Mask bottom of sun with perspective floor
    final floorRect = Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY);
    canvas.drawRect(
      floorRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(c0, c1, 0.32)!, c0, Color.lerp(c0, Colors.black, 0.4)!],
        ).createShader(floorRect),
    );

    // 3D perspective receding grid lines
    final vanish = Offset(size.width * 0.5 + math.sin(ry) * 24, horizonY);
    const cols = 12;
    for (var i = -cols; i <= cols; i++) {
      final bx = size.width * 0.5 + i * (size.width * 0.18);
      final alpha = (1.0 - (i.abs() / (cols + 1))).clamp(0.16, 0.85);
      canvas.drawLine(
        vanish,
        Offset(bx, size.height + 20),
        Paint()
          ..strokeWidth = 1.25
          ..color = c2.withValues(alpha: alpha * 0.82),
      );
    }

    final scroll = config.autoOrbit ? (time * 0.9) % 1.0 : 0.0;
    const rows = 14;
    for (var r = 0; r < rows; r++) {
      final t = (r + scroll) / rows;
      final zCurve = math.pow(t, 2.2).toDouble();
      final y = horizonY + zCurve * (size.height - horizonY);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..strokeWidth = 0.8 + t * 1.4
          ..color = Color.lerp(c2, c3, t)!.withValues(alpha: 0.25 + t * 0.65),
      );
    }

    // Horizon glow line
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      Paint()
        ..strokeWidth = 2.6
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 * config.glow)
        ..color = c3.withValues(alpha: 0.9),
    );
  }

  void _paintPrismRings(
    Canvas canvas,
    Offset center,
    double unit,
    double focal,
    double rx,
    double ry,
    double rz,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
  ) {
    // Glowing inner core sphere
    final coreR = unit * 0.28;
    canvas.drawCircle(
      center,
      coreR * 1.8,
      Paint()
        ..shader = RadialGradient(
          colors: [c3.withValues(alpha: 0.85), c2.withValues(alpha: 0.3), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: coreR * 1.8)),
    );
    canvas.drawCircle(
      center,
      coreR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [Colors.white, c3, c1],
        ).createShader(Rect.fromCircle(center: center, radius: coreR)),
    );

    final ringSpecs = [
      (0.58, 0.3, 0.1, c3, 6.0),
      (0.78, -0.65, 0.5, c2, 5.0),
      (0.98, 0.85, -0.45, c1, 4.2),
      (1.18, -0.25, 0.9, c3, 3.0),
    ];

    for (var idx = 0; idx < ringSpecs.length; idx++) {
      final (r, ox, oz, col, sw) = ringSpecs[idx];
      final path = Path();
      const segs = 60;
      final spinY = ry * (idx.isEven ? 1.0 : -0.85) + idx * 0.6;
      for (var s = 0; s <= segs; s++) {
        final a = (s / segs) * math.pi * 2;
        final pt = _Vec3(math.cos(a) * r, 0, math.sin(a) * r)
            .rotate(rx + ox, spinY, rz + oz);
        final p = _project(pt, center, unit, focal);
        if (s == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      if (config.glow > 0.1) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = sw * 2.1
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * config.glow)
            ..color = col.withValues(alpha: 0.38 * config.glow),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = config.renderMode == Scene3DRenderMode.wireframe ? 2.0 : sw
          ..color = col.withValues(alpha: config.renderMode == Scene3DRenderMode.glass ? 0.62 : 0.92),
      );
    }
  }

  void _paintCrystalPoly(
    Canvas canvas,
    Offset center,
    double unit,
    double focal,
    double rx,
    double ry,
    double rz,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
  ) {
    final verts = [
      const _Vec3(0, -1.25, 0), // top apex
      const _Vec3(0.76, 0, 0),
      const _Vec3(0, 0, 0.76),
      const _Vec3(-0.76, 0, 0),
      const _Vec3(0, 0, -0.76),
      const _Vec3(0, 1.25, 0), // bottom apex
    ].map((v) => v.rotate(rx, ry, rz)).toList();

    const triIdx = [
      [0, 1, 2],
      [0, 2, 3],
      [0, 3, 4],
      [0, 4, 1],
      [5, 2, 1],
      [5, 3, 2],
      [5, 4, 3],
      [5, 1, 4],
    ];

    final faces = [
      for (final f in triIdx)
        (
          pts: [verts[f[0]], verts[f[1]], verts[f[2]]],
          z: (verts[f[0]].z + verts[f[1]].z + verts[f[2]].z) / 3,
        ),
    ]..sort((a, b) => b.z.compareTo(a.z));

    for (final f in faces) {
      _drawPolyFace(canvas, f.pts, center, unit, focal, c1, c2, c3, f.z);
    }

    // Inner glowing octahedron wireframe core
    final inner = [
      const _Vec3(0, -0.58, 0),
      const _Vec3(0.36, 0, 0),
      const _Vec3(0, 0, 0.36),
      const _Vec3(-0.36, 0, 0),
      const _Vec3(0, 0, -0.36),
      const _Vec3(0, 0.58, 0),
    ].map((v) => _project(v.rotate(-rx * 0.6, -ry * 1.3, rz), center, unit, focal)).toList();
    final innerPaint = Paint()
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.55 + config.glow * 0.3);
    for (var i = 1; i <= 4; i++) {
      canvas.drawLine(inner[0], inner[i], innerPaint);
      canvas.drawLine(inner[5], inner[i], innerPaint);
      canvas.drawLine(inner[i], inner[i == 4 ? 1 : i + 1], innerPaint);
    }
  }

  void _paintHyperTunnel(
    Canvas canvas,
    Offset center,
    double unit,
    double focal,
    double rx,
    double ry,
    Color c0,
    Color c1,
    Color c2,
    Color c3,
  ) {
    final shift = config.autoOrbit ? (time * 0.55) % 1.0 : 0.0;
    const rings = 12;
    const sides = 6;
    for (var i = rings; i >= 0; i--) {
      final t = ((i + shift) / rings).clamp(0.02, 1.0);
      final z = (1.0 - t) * 4.8 - 0.6;
      final r = 1.55;
      final rot = t * 0.7 + ry * 0.3;
      final path = Path();
      for (var s = 0; s <= sides; s++) {
        final a = (s / sides) * math.pi * 2 + rot;
        final pt = _Vec3(
          math.cos(a) * r + math.sin(ry) * (1 - t) * 0.4,
          math.sin(a) * r + math.sin(rx - 0.35) * (1 - t) * 0.4,
          z,
        );
        final p = _project(pt, center, unit, focal);
        if (s == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      final col = Color.lerp(c1, sColor(i, c2, c3), t)!;
      if (config.glow > 0.15 && i % 2 == 0) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.6 + t * 3.0
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 * config.glow)
            ..color = col.withValues(alpha: t * 0.34 * config.glow),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1 + t * 2.2
          ..color = col.withValues(alpha: 0.18 + t * 0.8),
      );
    }
  }

  Color sColor(int idx, Color c2, Color c3) => idx.isEven ? c2 : c3;

  @override
  bool shouldRepaint(covariant Scene3DPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.config.type != config.type ||
        oldDelegate.config.renderMode != config.renderMode ||
        oldDelegate.config.rotX != config.rotX ||
        oldDelegate.config.rotY != config.rotY ||
        oldDelegate.config.rotZ != config.rotZ ||
        oldDelegate.config.zoom != config.zoom ||
        oldDelegate.config.depth != config.depth ||
        oldDelegate.config.glow != config.glow ||
        oldDelegate.config.starDensity != config.starDensity ||
        oldDelegate.config.autoOrbit != config.autoOrbit ||
        oldDelegate.config.colors != config.colors;
  }
}

/// Interactive wrapper that animates auto-orbiting 3D scenes smoothly and lets
/// users drag to spin/tilt the 3D object directly.
class Scene3DView extends StatefulWidget {
  const Scene3DView({
    super.key,
    required this.config,
    this.animate = true,
    this.interactive = false,
    this.onAngleChanged,
  });

  final Scene3DConfig config;
  final bool animate;
  final bool interactive;
  final void Function(double rotX, double rotY)? onAngleChanged;

  @override
  State<Scene3DView> createState() => _Scene3DViewState();
}

class _Scene3DViewState extends State<Scene3DView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );
    if (widget.animate && widget.config.autoOrbit) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant Scene3DView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldRun = widget.animate && widget.config.autoOrbit;
    if (shouldRun && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldRun && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final t = widget.animate && widget.config.autoOrbit
            ? _controller.value * math.pi * 2 * widget.config.orbitSpeed * 3
            : 0.0;
        return CustomPaint(
          painter: Scene3DPainter(config: widget.config, time: t),
          child: const SizedBox.expand(),
        );
      },
    );

    if (!widget.interactive) return child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (details) {
        widget.onAngleChanged?.call(
          (widget.config.rotX - details.delta.dy * 0.012).clamp(-1.4, 1.4),
          widget.config.rotY + details.delta.dx * 0.012,
        );
      },
      child: child,
    );
  }
}
