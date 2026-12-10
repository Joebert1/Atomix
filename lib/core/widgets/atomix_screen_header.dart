import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_typography.dart';

/// Screen title block shown at the top of the feature screens.
///
/// The title and subtitle sit directly on [AtomixBackground], whose gradient
/// runs from light sky blue `#4FC3F7` at the top to `#1565C0` at the bottom.
/// White text measured only 2.00:1 against the light end and the `white70`
/// subtitle about 1.6:1 — both well under the WCAG AA 4.5:1 floor for body
/// text, which is what made these headers hard to read on a phone.
///
/// The reference document uses a dark navy header band behind white text on
/// every screen it illustrates (V-01, V-11, V-30, V-34), so the panel below
/// follows the source rather than inventing a new treatment, and it keeps the
/// ATOMIX blue identity and the background intact.
class AtomixScreenHeader extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool compact;

  const AtomixScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  /// Opaque enough that white text clears WCAG AA over the whole gradient.
  static const Color panelColor = AppColors.headerNavy;

  @override
  State<AtomixScreenHeader> createState() => _AtomixScreenHeaderState();
}

class _AtomixScreenHeaderState extends State<AtomixScreenHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AtomixScreenHeader.panelColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.secondaryBlue.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Decorative small flask
                  Positioned(
                    bottom: 0,
                    right: constraints.maxWidth * 0.40,
                    child: Transform.translate(
                      offset: Offset(0, 2 * _controller.value),
                      child: const Icon(
                        Icons.science_outlined,
                        color: Colors.white24,
                        size: 32,
                      ),
                    ),
                  ),

                  // Decorative Atom
                  Positioned(
                    top: -5,
                    left: 5,
                    child: Transform.translate(
                      offset: Offset(0, -3 * _controller.value),
                      child: const Icon(
                        Icons.blur_on,
                        color: Colors.white24,
                        size: 24,
                      ),
                    ),
                  ),

                  // Decorative bubbles
                  Positioned(
                    top: 10,
                    left: constraints.maxWidth * 0.35,
                    child: Transform.translate(
                      offset: Offset(0, -4 * _controller.value),
                      child: const Icon(
                        Icons.bubble_chart,
                        color: Colors.white24,
                        size: 20,
                      ),
                    ),
                  ),

                  // Main Content Layout
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: isMobile
                            ? 68
                            : 62, // Generous width for title on mobile
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              style: AppTypography.screenTitle.copyWith(
                                color: Colors.white,
                                fontSize: isMobile ? 24 : 30,
                                height: 1.15,
                              ),
                              textAlign: TextAlign.left,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.subtitle,
                              style: AppTypography.bodySecondary.copyWith(
                                color: Colors.white,
                                fontSize: isMobile ? 14 : 18,
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: isMobile ? 32 : 38, // Compact emblem allocation
                        child: Container(
                          constraints: BoxConstraints(
                            maxHeight: widget.compact
                                ? (isMobile ? 50 : 70)
                                : (isMobile
                                      ? 68
                                      : 100), // Clean compact header limit
                          ),
                          alignment: Alignment.centerRight,
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
