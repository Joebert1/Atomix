import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../../core/audio/audio_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../widgets/element_chip.dart';

/// Element data required by Session 1 LEARN (PDF page 1).
class _LearnElementData {
  final String symbol;
  final String name;
  final int atomicNumber;
  final int massNumber;
  final int protons;
  final int neutrons;
  final int electrons;
  final List<int> electronShells;
  final String? latinOrigin;
  final String originNote;
  final String capitalizationNote;

  const _LearnElementData({
    required this.symbol,
    required this.name,
    required this.atomicNumber,
    required this.massNumber,
    required this.protons,
    required this.neutrons,
    required this.electrons,
    required this.electronShells,
    this.latinOrigin,
    required this.originNote,
    required this.capitalizationNote,
  });
}

/// Authoritative callout elements specified on PDF page 1.
const List<_LearnElementData> _kLearnElements = [
  _LearnElementData(
    symbol: 'Na',
    name: 'Sodium',
    atomicNumber: 11,
    massNumber: 23,
    protons: 11,
    neutrons: 12,
    electrons: 11,
    electronShells: [2, 8, 1],
    latinOrigin: 'Natrium',
    originNote: 'From the Latin Natrium. N is nitrogen; Na is sodium.',
    capitalizationNote:
        'First letter "N" is uppercase, second letter "a" is strictly lowercase.',
  ),
  _LearnElementData(
    symbol: 'Cl',
    name: 'Chlorine',
    atomicNumber: 17,
    massNumber: 35,
    protons: 17,
    neutrons: 18,
    electrons: 17,
    electronShells: [2, 8, 7],
    originNote: 'From the Greek chloros, meaning pale green gas.',
    capitalizationNote:
        'Capital "C" with lowercase "l". Never write "CL" with two capital letters.',
  ),
  _LearnElementData(
    symbol: 'O',
    name: 'Oxygen',
    atomicNumber: 8,
    massNumber: 16,
    protons: 8,
    neutrons: 8,
    electrons: 8,
    electronShells: [2, 6],
    originNote: 'Single-letter symbol representing life-supporting Oxygen gas.',
    capitalizationNote:
        'Single-letter symbol: written as one capital letter "O".',
  ),
  _LearnElementData(
    symbol: 'H',
    name: 'Hydrogen',
    atomicNumber: 1,
    massNumber: 1,
    protons: 1,
    neutrons: 0,
    electrons: 1,
    electronShells: [1],
    originNote: 'The simplest and lightest chemical element in the universe.',
    capitalizationNote:
        'Single-letter symbol: always a single capital letter "H".',
  ),
  _LearnElementData(
    symbol: 'Fe',
    name: 'Iron',
    atomicNumber: 26,
    massNumber: 56,
    protons: 26,
    neutrons: 30,
    electrons: 26,
    electronShells: [2, 8, 14, 2],
    latinOrigin: 'Ferrum',
    originNote: 'From the Latin Ferrum. F is fluorine; Fe is iron.',
    capitalizationNote:
        'Capital "F" with lowercase "e". Always read both letters carefully.',
  ),
];

/// Interactive Split-Screen 3D Atomic Model & Element Card View.
///
/// Implements the PDF Page 1 specification:
/// "Split-screen layout: left side displays interactive 3D atomic model viewer
/// with zoom and rotation tools; right side hosts element information cards
/// detailing Berzelius notation rules and historical origins."
class AtomicStructureView extends StatefulWidget {
  const AtomicStructureView({super.key});

  @override
  State<AtomicStructureView> createState() => _AtomicStructureViewState();
}

class _AtomicStructureViewState extends State<AtomicStructureView>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  double _rotationX = 0.2;
  double _rotationY = 0.3;
  double _scale = 1.0;
  late final AnimationController _animController;

  _LearnElementData get _current => _kLearnElements[_selectedIndex];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (WidgetsBinding.instance is WidgetsFlutterBinding) {
      _animController.repeat();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _selectElement(int index) {
    if (_selectedIndex == index) return;
    AudioController.instance.playSfx(SfxType.elementSelect);
    setState(() {
      _selectedIndex = index;
      _rotationX = 0.2;
      _rotationY = 0.3;
      _scale = 1.0;
    });
  }

  void _resetView() {
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      _rotationX = 0.2;
      _rotationY = 0.3;
      _scale = 1.0;
    });
  }

  void _zoomIn() {
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      _scale = (_scale + 0.2).clamp(0.6, 2.0);
    });
  }

  void _zoomOut() {
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      _scale = (_scale - 0.2).clamp(0.6, 2.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final elem = _current;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSplitWide = constraints.maxWidth >= 600;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.98),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header title with badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.blur_on_rounded,
                      color: AppColors.darkBlue,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Atomic Structure & Symbol Viewer',
                          style: AppTypography.cardTitle.copyWith(
                            color: AppColors.darkBlue,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'PDF Page 1 \u2022 Interactive 3D Model & Berzelius Rules',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Element Selector Strip (Na, Cl, O, H, Fe)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(_kLearnElements.length, (idx) {
                    final item = _kLearnElements[idx];
                    final isSel = idx == _selectedIndex;
                    final itemColor = elementColor(item.symbol);

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => _selectElement(idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSel ? AppColors.darkBlue : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSel
                                  ? AppColors.darkBlue
                                  : AppColors.primaryBlue.withValues(
                                      alpha: 0.3,
                                    ),
                              width: isSel ? 2.0 : 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSel
                                    ? Colors.black.withValues(alpha: 0.15)
                                    : Colors.black.withValues(alpha: 0.03),
                                blurRadius: isSel ? 6 : 2,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: itemColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  item.symbol,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.name,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isSel
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Z = ${item.atomicNumber}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: isSel
                                          ? Colors.white70
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Split-Screen Content (or Stacked on narrow screens)
              if (isSplitWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: _buildVisualizerPanel(elem)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(flex: 5, child: _buildInfoPanel(elem)),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildVisualizerPanel(elem),
                    const SizedBox(height: AppSpacing.md),
                    _buildInfoPanel(elem),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVisualizerPanel(_LearnElementData elem) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF001E3D), // Deep cosmos navy
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.secondaryBlue.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // 3D Atomic Canvas with drag rotation
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _rotationY += details.delta.dx * 0.015;
                _rotationX -= details.delta.dy * 0.015;
              });
            },
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: Container(
                height: 220,
                width: double.infinity,
                color: Colors.transparent,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Canvas animation
                    AnimatedBuilder(
                      animation: _animController,
                      builder: (context, _) {
                        return CustomPaint(
                          size: const Size(double.infinity, 220),
                          painter: _AtomicStructurePainter(
                            elem: elem,
                            rotationX: _rotationX,
                            rotationY: _rotationY,
                            scale: _scale,
                            orbitProgress: _animController.value,
                          ),
                        );
                      },
                    ),

                    // Gesture guidance overlay
                    Positioned(
                      top: 8,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.touch_app_rounded,
                              size: 12,
                              color: Colors.white70,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Drag to rotate 3D atom',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Controls bar (Zoom In, Zoom Out, Reset)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF00152B),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(18),
              ),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Zoom: ${(_scale * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _controlButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'Zoom Out',
                      onPressed: _zoomOut,
                    ),
                    const SizedBox(width: 6),
                    _controlButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Zoom In',
                      onPressed: _zoomIn,
                    ),
                    const SizedBox(width: 6),
                    _controlButton(
                      icon: Icons.refresh_rounded,
                      tooltip: 'Reset View',
                      onPressed: _resetView,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }

  Widget _buildInfoPanel(_LearnElementData elem) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Isotopic symbol & name header
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: elementColor(elem.symbol),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  elem.symbol,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      elem.name,
                      style: AppTypography.screenTitle.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Atomic Number (Z): ${elem.atomicNumber}  \u2022  Mass (A): ${elem.massNumber}',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Subatomic Particle Badges
          Row(
            children: [
              _particleBadge(
                'Protons',
                '${elem.protons} p\u207A',
                AppColors.accentRed,
                'Nuclear identity',
              ),
              const SizedBox(width: 6),
              _particleBadge(
                'Neutrons',
                '${elem.neutrons} n\u00B0',
                AppColors.textSecondary,
                'Mass stability',
              ),
              const SizedBox(width: 6),
              _particleBadge(
                'Electrons',
                '${elem.electrons} e\u207B',
                AppColors.primaryBlue,
                'Orbital shells',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Berzelius Capitalization Rule Callout
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.4),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.rule_rounded,
                      size: 16,
                      color: AppColors.darkBlue,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Berzelius Capitalization Rule',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  elem.capitalizationNote,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Historical / Latin Origin Callout
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: elem.latinOrigin != null
                  ? const Color(0xFFFFF8E1) // amber tint
                  : AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: elem.latinOrigin != null
                    ? AppColors.accentYellow.withValues(alpha: 0.6)
                    : AppColors.divider,
                width: 1.2,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  elem.latinOrigin != null
                      ? Icons.history_edu_rounded
                      : Icons.info_outline_rounded,
                  size: 16,
                  color: elem.latinOrigin != null
                      ? const Color(0xFFD97706)
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    elem.originNote,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _particleBadge(
    String label,
    String count,
    Color color,
    String subtext,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 1.2),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                count,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter that renders a 3D-styled interactive atomic model
/// with depth, concentric electron shells, and orbiting electrons.
class _AtomicStructurePainter extends CustomPainter {
  final _LearnElementData elem;
  final double rotationX;
  final double rotationY;
  final double scale;
  final double orbitProgress;

  _AtomicStructurePainter({
    required this.elem,
    required this.rotationX,
    required this.rotationY,
    required this.scale,
    required this.orbitProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) * 0.16 * scale;

    final ringPaint = Paint()
      ..color = Colors.cyanAccent.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final electronPaint = Paint()
      ..color = const Color(0xFF64FFDA)
      ..style = PaintingStyle.fill;

    // Draw orbital shells
    final shellCount = elem.electronShells.length;
    for (int i = 0; i < shellCount; i++) {
      final shellRadius = baseRadius + (i + 1) * 26.0 * scale;
      final electronCount = elem.electronShells[i];

      // Draw 3D tilted orbit ring
      canvas.save();
      canvas.translate(center.dx, center.dy);

      // Orbital inclination angle variation per shell
      final tilt = rotationX + (i * 0.3);
      final azimuth = rotationY + (i * 0.4);

      final path = Path();
      const points = 72;
      for (int p = 0; p <= points; p++) {
        final theta = (p / points) * 2 * math.pi;
        // 3D coordinate on circle in orbital plane
        final x3d = shellRadius * math.cos(theta);
        final y3d = shellRadius * math.sin(theta);
        // Rotate in 3D
        final rotX =
            x3d * math.cos(azimuth) - y3d * math.sin(tilt) * math.sin(azimuth);
        final rotY = y3d * math.cos(tilt);

        if (p == 0) {
          path.moveTo(rotX, rotY);
        } else {
          path.lineTo(rotX, rotY);
        }
      }
      path.close();
      canvas.drawPath(path, ringPaint);

      // Draw electrons along this shell orbit
      for (int e = 0; e < electronCount; e++) {
        final electronTheta =
            (e / electronCount) * 2 * math.pi +
            (orbitProgress * 2 * math.pi * (1.0 / (i + 1)));
        final x3d = shellRadius * math.cos(electronTheta);
        final y3d = shellRadius * math.sin(electronTheta);

        final rotX =
            x3d * math.cos(azimuth) - y3d * math.sin(tilt) * math.sin(azimuth);
        final rotY = y3d * math.cos(tilt);

        // Glow and electron sphere
        canvas.drawCircle(Offset(rotX, rotY), 4.5 * scale, electronPaint);
        canvas.drawCircle(
          Offset(rotX, rotY),
          7.0 * scale,
          Paint()
            ..color = Colors.cyanAccent.withValues(alpha: 0.25)
            ..style = PaintingStyle.fill,
        );
      }

      canvas.restore();
    }

    // Draw central 3D Nucleus
    final nucleusRadius = (16.0 + math.min(elem.protons, 14) * 0.8) * scale;
    final nucleusColor = elementColor(elem.symbol);

    final nucleusPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          Color.lerp(nucleusColor, Colors.white, 0.6)!,
          nucleusColor,
          Color.lerp(nucleusColor, Colors.black, 0.4)!,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: nucleusRadius));

    canvas.drawCircle(center, nucleusRadius, nucleusPaint);

    // Draw nucleus symbol text
    final textSpan = TextSpan(
      text: elem.symbol,
      style: TextStyle(
        fontSize: nucleusRadius * 0.9,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        shadows: const [
          Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(1, 1)),
        ],
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _AtomicStructurePainter oldDelegate) {
    return oldDelegate.elem != elem ||
        oldDelegate.rotationX != rotationX ||
        oldDelegate.rotationY != rotationY ||
        oldDelegate.scale != scale ||
        oldDelegate.orbitProgress != orbitProgress;
  }
}
