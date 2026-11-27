import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'wave_field.dart';

Color heatColor(double value) {
  final t = ((value + 1.0) / 2.0).clamp(0.0, 1.0);
  return HSVColor.fromAHSV(1.0, 215.0 - 215.0 * t, 0.85, 0.5 + 0.5 * t)
      .toColor();
}

void paintBackdrop(Canvas canvas, Size size) {
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.85,
        colors: [
          const Color(0xFF10203A),
          const Color(0xFF080D18),
          const Color(0xFF04060C),
        ],
      ).createShader(Offset.zero & size),
  );
}

/// 2D Chladni-style nodal pattern with radiating wavefronts.
class Cymatics2DPainter extends CustomPainter {
  final WaveField field;
  final bool showWavefronts;

  const Cymatics2DPainter({required this.field, this.showWavefronts = true});

  @override
  void paint(Canvas canvas, Size size) {
    paintBackdrop(canvas, size);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = min(size.width, size.height) * 0.46;

    if (showWavefronts) {
      final rings = 5 + (field.normalised * 13).round();
      for (var i = 1; i <= rings; i++) {
        final r = radius * i / rings;
        final pulse = 0.5 + 0.5 * sin(i * 0.85 - field.phase());
        canvas.drawCircle(
          Offset(cx, cy),
          r,
          Paint()
            ..color = Color.fromARGB(
              (28 + pulse * 60).round(),
              90,
              200,
              255,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.6 + pulse * 1.1,
        );
      }
    }

    const steps = 66;
    final step = min(size.width, size.height) / steps;
    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (var iy = 0; iy < steps; iy++) {
      final y = (iy / (steps - 1) - 0.5) * 2.0;
      for (var ix = 0; ix < steps; ix++) {
        final x = (ix / (steps - 1) - 0.5) * 2.0;
        final n = field.node(x, y) * field.damping(x, y);
        if (n < 0.22) continue;
        dotPaint.color = Color.fromARGB(
          (70 + n * 185).round(),
          (120 + n * 135).round(),
          (210 + n * 45).round(),
          255,
        );
        canvas.drawCircle(
          Offset(cx + (ix - (steps - 1) / 2) * step,
              cy + (iy - (steps - 1) / 2) * step),
          0.5 + n * 1.9,
          dotPaint,
        );
      }
    }

    canvas.drawCircle(
      Offset(cx, cy),
      3.5,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant Cymatics2DPainter oldDelegate) =>
      oldDelegate.field != field ||
      oldDelegate.showWavefronts != showWavefronts;
}

/// Pseudo-3D height field: a vibrating membrane seen in perspective.
class Cymatics3DPainter extends CustomPainter {
  final WaveField field;

  const Cymatics3DPainter({required this.field});

  @override
  void paint(Canvas canvas, Size size) {
    paintBackdrop(canvas, size);

    const steps = 32;
    final cx = size.width / 2;
    final cy = size.height * 0.56;
    final base = min(size.width, size.height) * 0.31;
    final ax = 0.60 + 0.08 * sin(field.time * 0.17);
    final ay = field.time * 0.13;

    final points = List<List<Offset>>.generate(steps, (_) => List.filled(steps, Offset.zero));
    final heights = List<List<double>>.generate(steps, (_) => List.filled(steps, 0.0));
    final depths = List<List<double>>.generate(steps, (_) => List.filled(steps, 0.0));

    for (var iy = 0; iy < steps; iy++) {
      final y = (iy / (steps - 1) - 0.5) * 2.0;
      for (var ix = 0; ix < steps; ix++) {
        final x = (ix / (steps - 1) - 0.5) * 2.0;
        final z = field.sample(x, y) * field.damping(x, y) * 0.32;

        final rx = x * cos(ay) - y * sin(ay);
        final ry = y * cos(ax) - z * sin(ax);
        final depth = y * sin(ax) + z * cos(ax);
        final perspective = 3.6 / (3.6 + depth * 0.45);
        final s = base * perspective;

        points[iy][ix] = Offset(
          cx + rx * s,
          cy + ry * s + depth * 0.10 * s,
        );
        heights[iy][ix] = z;
        depths[iy][ix] = depth;
      }
    }

    // Soft shadow under the surface.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + base * 0.72),
        width: base * 1.9,
        height: base * 0.42,
      ),
      Paint()
        ..color = const Color(0x22000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // Translucent filled quads.
    for (var iy = 0; iy < steps - 1; iy++) {
      for (var ix = 0; ix < steps - 1; ix++) {
        final h = (heights[iy][ix] +
                heights[iy + 1][ix] +
                heights[iy][ix + 1] +
                heights[iy + 1][ix + 1]) /
            4.0;
        final path = Path()
          ..moveTo(points[iy][ix].dx, points[iy][ix].dy)
          ..lineTo(points[iy][ix + 1].dx, points[iy][ix + 1].dy)
          ..lineTo(points[iy + 1][ix + 1].dx, points[iy + 1][ix + 1].dy)
          ..lineTo(points[iy + 1][ix].dx, points[iy + 1][ix].dy)
          ..close();
        canvas.drawPath(
          path,
          Paint()
            ..color = heatColor(h * 2.4).withValues(alpha: 0.30)
            ..style = PaintingStyle.fill,
        );
      }
    }

    // Wireframe rows and columns.
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;
    for (var iy = 0; iy < steps; iy++) {
      final path = Path();
      for (var ix = 0; ix < steps; ix++) {
        final p = points[iy][ix];
        if (ix == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      linePaint.color = heatColor(heights[iy][steps ~/ 2] * 2.2).withValues(alpha: 0.75);
      canvas.drawPath(path, linePaint);
    }
    for (var ix = 0; ix < steps; ix++) {
      final path = Path();
      for (var iy = 0; iy < steps; iy++) {
        final p = points[iy][ix];
        if (iy == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      linePaint.color = heatColor(heights[steps ~/ 2][ix] * 2.2).withValues(alpha: 0.6);
      canvas.drawPath(path, linePaint);
    }

    // Bright nodal points on the membrane.
    final nodePaint = Paint()..style = PaintingStyle.fill;
    for (var iy = 1; iy < steps - 1; iy += 2) {
      for (var ix = 1; ix < steps - 1; ix += 2) {
        final x = (ix / (steps - 1) - 0.5) * 2.0;
        final y = (iy / (steps - 1) - 0.5) * 2.0;
        final n = field.node(x, y) * field.damping(x, y);
        if (n < 0.55) continue;
        nodePaint.color = Color.fromARGB((n * 220).round(), 200, 245, 255);
        canvas.drawCircle(points[iy][ix], 1.5 + n * 1.6, nodePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant Cymatics3DPainter oldDelegate) =>
      oldDelegate.field != field;
}

/// A rotating 4D hyper-projection where time is the fourth axis.
class Cymatics4DPainter extends CustomPainter {
  final WaveField field;

  const Cymatics4DPainter({required this.field});

  List<Offset> _vertices(Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = min(size.width, size.height) * 0.23;
    final a = field.phase() * 0.42 + 0.35;
    final b = field.phase() * 0.31 - 0.2;
    final c = field.time * 0.09;

    final result = <Offset>[];
    for (var i = 0; i < 16; i++) {
      var x = (i & 1) == 0 ? -1.0 : 1.0;
      var y = (i & 2) == 0 ? -1.0 : 1.0;
      var z = (i & 4) == 0 ? -1.0 : 1.0;
      var w = (i & 8) == 0 ? -1.0 : 1.0;

      final x1 = x * cos(a) - w * sin(a);
      final w1 = x * sin(a) + w * cos(a);
      final z1 = z * cos(b) - w1 * sin(b);
      final w2 = z * sin(b) + w1 * cos(b);
      final y1 = y * cos(c) - z1 * sin(c);
      final z2 = y * sin(c) + z1 * cos(c);

      final mod = field.sample(x1 * 0.55, y1 * 0.55) * 0.11;
      final X = (x1 + mod) * 1.0;
      final Y = (y1 + mod * 0.4) * 1.0;
      final Z = (z2 + mod * 0.6) * 1.0;
      final perspective = 2.7 / (2.7 - w2 * 0.55);

      result.add(Offset(
        cx + X * perspective * scale,
        cy + Y * perspective * scale - Z * 0.20 * scale,
      ));
    }
    return result;
  }

  @override
  void paint(Canvas canvas, Size size) {
    paintBackdrop(canvas, size);
    final vertices = _vertices(size);

    // Faint outer orbital rings hint at the time axis.
    final rings = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (var i = 0; i < 3; i++) {
      rings.color = Color.fromARGB(40 + i * 18, 120, 190, 255);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: size.width * (0.62 + i * 0.10),
          height: size.height * (0.34 + i * 0.07),
        ),
        rings,
      );
    }

    // Tesseract edges: vertices differing in exactly one bit.
    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 0; i < 16; i++) {
      for (var j = i + 1; j < 16; j++) {
        final diff = i ^ j;
        if ((diff & (diff - 1)) != 0) continue;
        final t = (i / 15.0 + j / 15.0) / 2.0;
        edgePaint.color = HSVColor.fromAHSV(0.85, 200 + t * 110, 0.85, 0.95)
            .toColor();
        canvas.drawLine(vertices[i], vertices[j], edgePaint);
      }
    }

    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 16; i++) {
      final t = i / 15.0;
      final n = field.node((i % 4 - 1.5) / 1.5, ((i ~/ 4) % 4 - 1.5) / 1.5);
      dotPaint.color = HSVColor.fromAHSV(1.0, 190 + t * 120, 0.9, 0.75 + n * 0.25)
          .toColor();
      canvas.drawCircle(vertices[i], 2.6 + n * 2.4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant Cymatics4DPainter oldDelegate) =>
      oldDelegate.field != field;
}
