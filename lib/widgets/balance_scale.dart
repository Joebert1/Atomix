import 'dart:math' as math;
import 'package:flutter/material.dart';

class BalanceScale extends StatelessWidget {
  final double leftWeight;
  final double rightWeight;

  const BalanceScale({
    super.key,
    required this.leftWeight,
    required this.rightWeight,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate tilt angle based on weights.
    double targetTilt = 0.0;
    if (leftWeight > rightWeight) {
      targetTilt = -0.2; // Tilt left
    } else if (rightWeight > leftWeight) {
      targetTilt = 0.2; // Tilt right
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: targetTilt),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, angle, child) {
        return SizedBox(
          height: 220,
          width: double.infinity,
          child: CustomPaint(painter: ScalePainter(tiltAngle: angle)),
        );
      },
    );
  }
}

class ScalePainter extends CustomPainter {
  final double tiltAngle;

  ScalePainter({required this.tiltAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    // Keep beam width relative to screen width, but cap it so it doesn't get too large
    final double beamWidth = math.min(size.width * 0.7, 300.0);
    final double beamHeight = 10.0;

    // We'll define a few metallic gradients and shadows
    final double bottomY = size.height - 20;

    // Draw base (3D frustum or simple rounded rects with gradient)
    _drawBase(canvas, cx, bottomY);

    // Pivot center
    final Offset pivot = Offset(cx, cy - 20);

    // Draw central pillar
    _drawPillar(canvas, cx, pivot.dy, bottomY);

    // Transform for the beam tilt
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(tiltAngle);
    canvas.translate(-pivot.dx, -pivot.dy);

    // Draw beam
    _drawBeam(canvas, pivot, beamWidth, beamHeight);

    canvas.restore();

    // The pans hang from the ends of the beam.
    // Since the beam tilts, we need to calculate the actual end points of the beam.
    final double dx = (beamWidth / 2) * math.cos(tiltAngle);
    final double dy = (beamWidth / 2) * math.sin(tiltAngle);

    final Offset leftEnd = Offset(pivot.dx - dx, pivot.dy - dy);
    final Offset rightEnd = Offset(pivot.dx + dx, pivot.dy + dy);

    // Draw chains and pans (they hang straight down)
    _drawPanAndChains(canvas, leftEnd, 80);
    _drawPanAndChains(canvas, rightEnd, 80);

    // Draw pivot cover (so it covers the beam)
    _drawPivot(canvas, pivot);
  }

  void _drawBase(Canvas canvas, double x, double bottomY) {
    // Base bottom shadow
    final Rect baseRect = Rect.fromCenter(
      center: Offset(x, bottomY),
      width: 150,
      height: 26,
    );
    final RRect rrect = RRect.fromRectAndRadius(
      baseRect,
      const Radius.circular(13),
    );

    canvas.drawRRect(
      rrect.shift(const Offset(0, 8)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Base body gradient
    final Paint basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.grey.shade400,
          Colors.grey.shade600,
          Colors.grey.shade800,
        ],
      ).createShader(baseRect);

    canvas.drawRRect(rrect, basePaint);

    // Base top lip (lighter)
    final Rect lipRect = Rect.fromCenter(
      center: Offset(x, bottomY - 10),
      width: 130,
      height: 12,
    );
    final RRect rlip = RRect.fromRectAndRadius(
      lipRect,
      const Radius.circular(6),
    );
    final Paint lipPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.grey.shade300, Colors.grey.shade500],
      ).createShader(lipRect);

    canvas.drawRRect(rlip, lipPaint);
  }

  void _drawPillar(Canvas canvas, double cx, double topY, double bottomY) {
    final Rect pillarRect = Rect.fromLTRB(cx - 12, topY, cx + 12, bottomY);

    // Shadow
    canvas.drawRect(
      pillarRect.shift(const Offset(5, 0)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Metallic gradient
    final Paint pillarPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.grey.shade600,
          Colors.grey.shade300,
          Colors.grey.shade400,
          Colors.grey.shade700,
        ],
        stops: const [0.0, 0.3, 0.6, 1.0],
      ).createShader(pillarRect);

    canvas.drawRect(pillarRect, pillarPaint);

    // Pillar details (horizontal lines)
    final Paint linePaint = Paint()
      ..color = Colors.grey.shade800
      ..strokeWidth = 1.0;
    for (double y = topY + 20; y < bottomY - 10; y += 20) {
      canvas.drawLine(Offset(cx - 12, y), Offset(cx + 12, y), linePaint);
      canvas.drawLine(
        Offset(cx - 12, y + 1),
        Offset(cx + 12, y + 1),
        Paint()..color = Colors.grey.shade300,
      );
    }
  }

  void _drawBeam(Canvas canvas, Offset pivot, double width, double height) {
    final Rect beamRect = Rect.fromCenter(
      center: pivot,
      width: width,
      height: height,
    );
    final RRect rbeam = RRect.fromRectAndRadius(
      beamRect,
      const Radius.circular(5),
    );

    // Shadow
    canvas.drawRRect(
      rbeam.shift(const Offset(0, 6)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    final Paint beamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFF5F5F5),
          const Color(0xFFBDBDBD),
          const Color(0xFF616161),
        ],
      ).createShader(beamRect);

    canvas.drawRRect(rbeam, beamPaint);

    // Draw rings at the ends for the chains
    final Paint ringPaint = Paint()
      ..color = Colors.grey.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(
      Offset(pivot.dx - width / 2, pivot.dy + height / 2 + 2),
      5,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(pivot.dx + width / 2, pivot.dy + height / 2 + 2),
      5,
      ringPaint,
    );
  }

  void _drawPanAndChains(Canvas canvas, Offset topCenter, double dropHeight) {
    final double panWidth = 76.0;
    final double panHeight = 18.0;
    final Offset panCenter = Offset(topCenter.dx, topCenter.dy + dropHeight);

    // Chains
    final Paint chainPaint = Paint()
      ..color = Colors.grey.shade500
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Draw three lines for chains (left, back-center, right)
    canvas.drawLine(
      topCenter,
      Offset(panCenter.dx - panWidth / 2 + 6, panCenter.dy),
      chainPaint,
    );
    canvas.drawLine(
      topCenter,
      Offset(panCenter.dx, panCenter.dy - 2),
      chainPaint,
    );
    canvas.drawLine(
      topCenter,
      Offset(panCenter.dx + panWidth / 2 - 6, panCenter.dy),
      chainPaint,
    );

    // Pan shadow
    final Rect panRect = Rect.fromCenter(
      center: panCenter,
      width: panWidth,
      height: panHeight,
    );
    canvas.drawArc(
      panRect.shift(const Offset(0, 15)),
      0,
      math.pi,
      true,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Pan (half ellipse/bowl shape)
    final Path panPath = Path()
      ..moveTo(panCenter.dx - panWidth / 2, panCenter.dy)
      ..quadraticBezierTo(
        panCenter.dx,
        panCenter.dy + panHeight * 2.2,
        panCenter.dx + panWidth / 2,
        panCenter.dy,
      )
      ..close();

    final Paint panPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.8),
        radius: 1.2,
        colors: [
          Colors.grey.shade300,
          Colors.grey.shade500,
          Colors.grey.shade900,
        ],
      ).createShader(panRect);

    canvas.drawPath(panPath, panPaint);

    // Pan top rim
    final Rect rimRect = Rect.fromCenter(
      center: panCenter,
      width: panWidth,
      height: 8,
    );
    canvas.drawOval(rimRect, Paint()..color = Colors.grey.shade400);
    canvas.drawOval(
      rimRect,
      Paint()
        ..color = Colors.grey.shade800
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );
    canvas.drawOval(
      rimRect.deflate(1.5),
      Paint()
        ..color = Colors.grey.shade200
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );
  }

  void _drawPivot(Canvas canvas, Offset pivot) {
    // Outer metallic ring
    final Paint pivotPaintOuter = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.amber.shade200,
          Colors.amber.shade600,
          Colors.amber.shade900,
        ],
      ).createShader(Rect.fromCircle(center: pivot, radius: 14));

    // Shadow
    canvas.drawCircle(
      pivot + const Offset(0, 3),
      14,
      Paint()
        ..color = Colors.black45
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    canvas.drawCircle(pivot, 14, pivotPaintOuter);

    // Inner shiny pin
    final Paint pivotPaintInner = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [Colors.white, Colors.amber.shade300],
      ).createShader(Rect.fromCircle(center: pivot, radius: 5));
    canvas.drawCircle(pivot, 5, pivotPaintInner);
  }

  @override
  bool shouldRepaint(covariant ScalePainter oldDelegate) {
    return oldDelegate.tiltAngle != tiltAngle;
  }
}
