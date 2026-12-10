import 'package:flutter/material.dart';
import '../../../widgets/atomix_card.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_colors.dart';
import 'dart:math' as math;

class AtomixModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final String? subtitle;

  const AtomixModuleCard({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.subtitle,
  });

  /// Main-axis extent a module tile needs, for use as a grid delegate's
  /// `mainAxisExtent`.
  ///
  /// The tile used to be sized by `childAspectRatio`, which on a 390 px phone
  /// gave a 171 px tile with only 139 px of text width. Clamping the label to a
  /// single line then truncated "Balance the Scale" to "Balance the Sc…" and
  /// "Coefficient Challenge" to "Coefficient Chall…".
  ///
  /// Sizing the tile from the content it must hold fixes the truncation, and
  /// scaling that budget with the user's text-scaler means an enlarged
  /// accessibility setting grows the tile instead of clipping the label again.
  static double tileExtent(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(18) / 18;
    const iconDiameter = 52.0;
    const titleLine = 18 * 1.25;
    const subtitleLine = 12 * 1.3;

    return AppSpacing.md * 2 +
        iconDiameter +
        AppSpacing.sm +
        titleLine * 2 * textScale +
        2 +
        subtitleLine * 2 * textScale +
        AppSpacing.sm;
  }

  @override
  Widget build(BuildContext context) {
    return AtomixCard(
      onTap: onTap,
      padding: EdgeInsets.zero, // We use custom padding inside the stack
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24), // Match AtomixCard radius
        child: Stack(
          children: [
            // Decorative background
            Positioned.fill(
              child: CustomPaint(
                painter: _ModuleIllustrationPainter(title, iconColor),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: iconColor.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 32, color: iconColor),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Two lines, not one: a single line is what truncated
                      // "Balance the Scale" and "Count the Atoms" on a phone.
                      Text(
                        title,
                        style: AppTypography.cardTitle.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleIllustrationPainter extends CustomPainter {
  final String moduleTitle;
  final Color themeColor;

  _ModuleIllustrationPainter(this.moduleTitle, this.themeColor);

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Offset.zero & size;

    // Richer gradient background for the card
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          themeColor.withValues(alpha: 0.25),
          themeColor.withValues(alpha: 0.1),
        ],
      ).createShader(bgRect);

    canvas.drawRect(bgRect, bgPaint);

    final shapePaint = Paint()
      ..color = themeColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final shapePaintDark = Paint()
      ..color = themeColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = themeColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    // Draw different vector shapes based on the module title
    if (moduleTitle.contains('Learn')) {
      // Books and pages
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.5, size.height * 0.2, 70, 90),
          const Radius.circular(8),
        ),
        shapePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.45, size.height * 0.3, 70, 90),
          const Radius.circular(8),
        ),
        shapePaintDark,
      );
      // Book lines
      for (int i = 0; i < 4; i++) {
        canvas.drawLine(
          Offset(size.width * 0.5, size.height * 0.4 + (i * 12)),
          Offset(size.width * 0.8, size.height * 0.4 + (i * 12)),
          outlinePaint..strokeWidth = 2,
        );
      }
    } else if (moduleTitle.contains('Practice')) {
      // Notebook and pencil
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.45, size.height * 0.15, 60, 100),
          const Radius.circular(4),
        ),
        shapePaintDark,
      );
      // Binder rings
      for (int i = 0; i < 4; i++) {
        canvas.drawCircle(
          Offset(size.width * 0.45, size.height * 0.3 + (i * 20)),
          6,
          outlinePaint,
        );
      }
      // Pencil
      canvas.save();
      canvas.translate(size.width * 0.8, size.height * 0.5);
      canvas.rotate(math.pi / 4);
      canvas.drawRect(const Rect.fromLTWH(-10, -30, 20, 80), shapePaint);
      canvas.drawPath(
        Path()
          ..moveTo(-10, -30)
          ..lineTo(0, -50)
          ..lineTo(10, -30)
          ..close(),
        shapePaintDark,
      );
      canvas.restore();
    } else if (moduleTitle.contains('Balance Game')) {
      // Balance Scale
      canvas.drawLine(
        Offset(size.width * 0.4, size.height * 0.4),
        Offset(size.width * 0.9, size.height * 0.3),
        outlinePaint..strokeWidth = 4,
      );
      canvas.drawLine(
        Offset(size.width * 0.65, size.height * 0.35),
        Offset(size.width * 0.65, size.height * 0.8),
        outlinePaint..strokeWidth = 6,
      );
      // Left pan
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width * 0.45, size.height * 0.65),
          radius: 25,
        ),
        0,
        math.pi,
        false,
        shapePaintDark,
      );
      // Right pan
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(size.width * 0.85, size.height * 0.55),
          radius: 25,
        ),
        0,
        math.pi,
        false,
        shapePaint,
      );
    } else if (moduleTitle.contains('Mini Games')) {
      // Puzzle pieces or game elements
      canvas.drawCircle(
        Offset(size.width * 0.7, size.height * 0.3),
        35,
        shapePaintDark,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.55, size.height * 0.4, 50, 50),
          const Radius.circular(8),
        ),
        shapePaint,
      );
      canvas.drawCircle(
        Offset(size.width * 0.85, size.height * 0.6),
        25,
        shapePaintDark,
      );
    } else if (moduleTitle.contains('Quiz')) {
      // Question mark and lightbulb motifs
      canvas.drawCircle(
        Offset(size.width * 0.75, size.height * 0.5),
        45,
        shapePaintDark,
      );
      final textPainter = TextPainter(
        text: TextSpan(
          text: '?',
          style: TextStyle(
            fontSize: 70,
            color: themeColor.withValues(alpha: 0.5),
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          size.width * 0.75 - textPainter.width / 2,
          size.height * 0.5 - textPainter.height / 2,
        ),
      );
    } else if (moduleTitle.contains('Periodic Table')) {
      // Element tiles
      _drawTile(
        canvas,
        Offset(size.width * 0.5, size.height * 0.1),
        shapePaint,
        outlinePaint,
        'H',
      );
      _drawTile(
        canvas,
        Offset(size.width * 0.75, size.height * 0.3),
        shapePaintDark,
        outlinePaint,
        'He',
      );
      _drawTile(
        canvas,
        Offset(size.width * 0.55, size.height * 0.6),
        shapePaint,
        outlinePaint,
        'Li',
      );
    } else {
      // Generic atom/chemistry shapes for others like AI Helper
      canvas.drawCircle(
        Offset(size.width * 0.7, size.height * 0.5),
        20,
        shapePaintDark,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.7, size.height * 0.5),
          width: 90,
          height: 35,
        ),
        outlinePaint,
      );
      canvas.save();
      canvas.translate(size.width * 0.7, size.height * 0.5);
      canvas.rotate(math.pi / 3);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 90, height: 35),
        outlinePaint,
      );
      canvas.restore();
    }
  }

  void _drawTile(
    Canvas canvas,
    Offset offset,
    Paint fill,
    Paint stroke,
    String text,
  ) {
    final rect = Rect.fromLTWH(offset.dx, offset.dy, 45, 50);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      stroke,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 24,
          color: stroke.color,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        offset.dx + 22.5 - textPainter.width / 2,
        offset.dy + 25 - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _ModuleIllustrationPainter oldDelegate) {
    return oldDelegate.moduleTitle != moduleTitle ||
        oldDelegate.themeColor != themeColor;
  }
}
