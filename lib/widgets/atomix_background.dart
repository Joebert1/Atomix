import 'dart:math' as math;
import 'package:flutter/material.dart';

class AtomixBackground extends StatefulWidget {
  final Widget child;

  const AtomixBackground({super.key, required this.child});

  @override
  State<AtomixBackground> createState() => _AtomixBackgroundState();
}

class _AtomixBackgroundState extends State<AtomixBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // 20-second slow, ambient animation loop
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4FC3F7), // Stronger sky/light-blue tone
            Color(0xFF2196F3), // Clear blue chemistry environment
            Color(0xFF1565C0), // Deeper blue layering
          ],
          stops: [0.0, 0.4, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient chemistry animation layer isolated in its own RepaintBoundary
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _ChemistryBackgroundPainter(_controller.value),
                );
              },
            ),
          ),
          // Actual UI Content isolated in its own RepaintBoundary
          RepaintBoundary(child: SafeArea(bottom: false, child: widget.child)),
        ],
      ),
    );
  }
}

class _ChemistryBackgroundPainter extends CustomPainter {
  final double progress;

  _ChemistryBackgroundPainter(this.progress);

  // Cached reusable Paint objects — eliminates >1,600 heap allocations/sec at 60Hz.
  static final Paint _cloudFill1 = Paint()
    ..color = Colors.white.withValues(alpha: 0.04)
    ..style = PaintingStyle.fill;

  static final Paint _cloudFill2 = Paint()
    ..color = Colors.white.withValues(alpha: 0.06)
    ..style = PaintingStyle.fill;

  static final Paint _cloudFill3 = Paint()
    ..color = Colors.white.withValues(alpha: 0.08)
    ..style = PaintingStyle.fill;

  static final Paint _whiteFill = Paint()
    ..color = Colors.white.withValues(alpha: 0.08)
    ..style = PaintingStyle.fill;

  static final Paint _faintWhiteFill = Paint()
    ..color = Colors.white.withValues(alpha: 0.05)
    ..style = PaintingStyle.fill;

  static final Paint _blueStroke = Paint()
    ..color = Colors.white.withValues(alpha: 0.12)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  static final Paint _faintBlueStroke = Paint()
    ..color = Colors.white.withValues(alpha: 0.08)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;

  static final Paint _neckLipStroke = Paint()
    ..color = Colors.white.withValues(alpha: 0.12)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.0;

  static final Paint _testTubeLipStroke = Paint()
    ..color = Colors.white.withValues(alpha: 0.08)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.0;

  static final Paint _doubleBondStroke = Paint()
    ..color = Colors.white.withValues(alpha: 0.08)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.6;

  static final Paint _nodePaintBlue = Paint()
    ..color = Colors.white.withValues(alpha: 0.12)
    ..style = PaintingStyle.fill;

  static final Paint _nodePaintFaintBlue = Paint()
    ..color = Colors.white.withValues(alpha: 0.08)
    ..style = PaintingStyle.fill;

  static final Paint _bubbleFill = Paint()..style = PaintingStyle.fill;
  static final Paint _bubbleStroke = Paint()..style = PaintingStyle.stroke;
  static final Paint _bubbleHighlight = Paint()..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    // Draw multi-layered clouds to create depth
    // Background layer
    _drawCloud(
      canvas,
      Offset(size.width * 0.1, size.height * 0.2),
      90,
      _cloudFill1,
    );
    _drawCloud(
      canvas,
      Offset(size.width * 0.85, size.height * 0.45),
      110,
      _cloudFill1,
    );
    _drawCloud(
      canvas,
      Offset(size.width * 0.3, size.height * 0.85),
      130,
      _cloudFill1,
    );

    // Midground layer
    _drawCloud(
      canvas,
      Offset(size.width * 0.9, size.height * 0.15),
      70,
      _cloudFill2,
    );
    _drawCloud(
      canvas,
      Offset(size.width * 0.15, size.height * 0.5),
      80,
      _cloudFill2,
    );

    // Foreground layer
    _drawCloud(
      canvas,
      Offset(size.width * 0.8, size.height * 0.8),
      60,
      _cloudFill3,
    );

    // Draw large decorative chemistry visuals
    // Top Left: Atom
    _drawAtom(
      canvas,
      Offset(size.width * 0.15, size.height * 0.12),
      _blueStroke,
      progress * 1.2,
      scale: 1.2,
    );

    // Top Right: Flask
    _drawFlask(
      canvas,
      Offset(size.width * 0.85, size.height * 0.1),
      _blueStroke,
      _faintWhiteFill,
      scale: 1.0,
      tilt: 0.2 + math.sin(progress * math.pi * 2) * 0.1,
    );

    // Upper Center: Large Molecule
    _drawMolecule(
      canvas,
      size,
      Offset(size.width * 0.5, size.height * 0.25),
      _faintBlueStroke,
      -progress * 0.5,
      scale: 1.5,
    );

    // Middle Edges: Small Bubbles and test tubes
    _drawTestTube(
      canvas,
      Offset(size.width * 0.05, size.height * 0.4),
      _faintBlueStroke,
      _faintWhiteFill,
      tilt: -0.4,
    );

    _drawMolecule(
      canvas,
      size,
      Offset(size.width * 0.95, size.height * 0.6),
      _faintBlueStroke,
      progress * 0.8,
      scale: 0.8,
    );

    // Lower area decorations
    _drawAtom(
      canvas,
      Offset(size.width * 0.2, size.height * 0.8),
      _faintBlueStroke,
      -progress,
      scale: 0.9,
    );

    _drawFlask(
      canvas,
      Offset(size.width * 0.85, size.height * 0.85),
      _faintBlueStroke,
      _cloudFill1,
      scale: 1.3,
      tilt: -0.2,
    );

    // Draw floating bubbles over everything
    _drawBubble(
      canvas,
      size,
      0.15,
      0.8,
      25,
      _whiteFill.color,
      _blueStroke.color,
      1.5,
      progress,
    );
    _drawBubble(
      canvas,
      size,
      0.5,
      0.4,
      15,
      _faintWhiteFill.color,
      _faintBlueStroke.color,
      1.2,
      (progress + 0.3) % 1.0,
    );
    _drawBubble(
      canvas,
      size,
      0.85,
      0.9,
      35,
      _whiteFill.color,
      _blueStroke.color,
      1.5,
      (progress + 0.6) % 1.0,
    );
    _drawBubble(
      canvas,
      size,
      0.7,
      0.3,
      20,
      _faintWhiteFill.color,
      _faintBlueStroke.color,
      1.2,
      (progress + 0.8) % 1.0,
    );
    _drawBubble(
      canvas,
      size,
      0.3,
      0.7,
      18,
      _whiteFill.color,
      _blueStroke.color,
      1.5,
      (progress + 0.1) % 1.0,
    );
    _drawBubble(
      canvas,
      size,
      0.6,
      0.95,
      28,
      _faintWhiteFill.color,
      _faintBlueStroke.color,
      1.2,
      (progress + 0.4) % 1.0,
    );
  }

  void _drawCloud(Canvas canvas, Offset center, double radius, Paint paint) {
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(
      center.translate(radius * 0.8, -radius * 0.3),
      radius * 0.7,
      paint,
    );
    canvas.drawCircle(
      center.translate(-radius * 0.7, radius * 0.2),
      radius * 0.8,
      paint,
    );
    canvas.drawCircle(center.translate(0, radius * 0.5), radius * 0.6, paint);
  }

  void _drawBubble(
    Canvas canvas,
    Size size,
    double xRatio,
    double startYRatio,
    double radius,
    Color fillColor,
    Color strokeColor,
    double strokeWidth,
    double progress,
  ) {
    final startY = size.height * startYRatio;
    final dy = startY - (progress * size.height * 0.5); // bubbles move up
    final dx = size.width * xRatio + math.sin(progress * math.pi * 4) * 20;

    // Fade out as it goes up
    final opacity = (1.0 - progress * 2.0).clamp(0.0, 1.0);
    if (opacity <= 0.0) return;

    _bubbleFill.color = fillColor.withValues(alpha: fillColor.a * opacity);
    _bubbleStroke
      ..color = strokeColor.withValues(alpha: strokeColor.a * opacity)
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(Offset(dx, dy), radius, _bubbleFill);
    canvas.drawCircle(Offset(dx, dy), radius, _bubbleStroke);

    // Bubble highlight
    _bubbleHighlight.color = Colors.white.withValues(alpha: opacity * 0.6);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(dx, dy), radius: radius * 0.6),
      -math.pi * 0.8,
      math.pi * 0.4,
      false,
      _bubbleHighlight,
    );
  }

  void _drawMolecule(
    Canvas canvas,
    Size size,
    Offset center,
    Paint strokePaint,
    double progress, {
    double scale = 1.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2);
    canvas.scale(scale);

    final nodePaint = strokePaint == _blueStroke
        ? _nodePaintBlue
        : _nodePaintFaintBlue;

    // Center atom
    canvas.drawCircle(Offset.zero, 12, nodePaint);

    // Connected atoms
    final offsets = [
      const Offset(0, -35),
      const Offset(30, 18),
      const Offset(-30, 18),
    ];

    for (final offset in offsets) {
      canvas.drawLine(Offset.zero, offset, strokePaint);
      canvas.drawCircle(offset, 8, nodePaint);
    }

    // Double bond line for visual interest
    canvas.drawLine(
      const Offset(5, -5),
      const Offset(35, 13),
      _doubleBondStroke,
    );

    canvas.restore();
  }

  void _drawAtom(
    Canvas canvas,
    Offset center,
    Paint strokePaint,
    double progress, {
    double scale = 1.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * math.pi * 2);
    canvas.scale(scale);

    // Orbitals
    final rect = Rect.fromCenter(center: Offset.zero, width: 70, height: 24);

    canvas.drawOval(rect, strokePaint);

    canvas.save();
    canvas.rotate(math.pi / 3);
    canvas.drawOval(rect, strokePaint);
    canvas.restore();

    canvas.save();
    canvas.rotate(-math.pi / 3);
    canvas.drawOval(rect, strokePaint);
    canvas.restore();

    // Nucleus
    final nodePaint = strokePaint == _blueStroke
        ? _nodePaintBlue
        : _nodePaintFaintBlue;
    canvas.drawCircle(Offset.zero, 6, nodePaint);
    // Draw electrons
    canvas.drawCircle(Offset(35, 0), 4, nodePaint);
    canvas.save();
    canvas.rotate(math.pi / 3);
    canvas.drawCircle(Offset(35, 0), 4, nodePaint);
    canvas.restore();
    canvas.save();
    canvas.rotate(-math.pi / 3);
    canvas.drawCircle(Offset(35, 0), 4, nodePaint);
    canvas.restore();

    canvas.restore();
  }

  void _drawFlask(
    Canvas canvas,
    Offset center,
    Paint strokePaint,
    Paint fillPaint, {
    double scale = 1.0,
    double tilt = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.rotate(tilt);

    final path = Path()
      ..moveTo(-10, -30) // top left neck
      ..lineTo(10, -30) // top right neck
      ..lineTo(10, -5) // bottom right neck
      ..quadraticBezierTo(35, 20, 25, 40) // right bowl
      ..quadraticBezierTo(0, 50, -25, 40) // bottom curve
      ..quadraticBezierTo(-35, 20, -10, -5) // left bowl
      ..close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Liquid line
    canvas.drawLine(const Offset(-22, 20), const Offset(22, 20), strokePaint);

    // Neck lip
    canvas.drawLine(
      const Offset(-15, -30),
      const Offset(15, -30),
      strokePaint == _blueStroke ? _neckLipStroke : _testTubeLipStroke,
    );

    canvas.restore();
  }

  void _drawTestTube(
    Canvas canvas,
    Offset center,
    Paint strokePaint,
    Paint fillPaint, {
    double scale = 1.0,
    double tilt = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.rotate(tilt);

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 20, height: 60),
      const Radius.circular(10),
    );

    canvas.drawRRect(rect, fillPaint);
    canvas.drawRRect(rect, strokePaint);

    // Liquid line
    canvas.drawLine(const Offset(-10, 0), const Offset(10, 0), strokePaint);

    // Lip
    canvas.drawLine(
      const Offset(-15, -30),
      const Offset(15, -30),
      strokePaint == _blueStroke ? _neckLipStroke : _testTubeLipStroke,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChemistryBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
