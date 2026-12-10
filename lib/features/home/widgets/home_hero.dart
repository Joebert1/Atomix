import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

class HomeHero extends StatefulWidget {
  const HomeHero({super.key});

  @override
  State<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends State<HomeHero>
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
      // We give it a subtle gradient overlay to make text pop more, maintaining the rich background underneath
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0.15), Colors.transparent],
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 10.0, // Minimal horizontal padding
        vertical: 8.0, // Reduced vertical padding
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Decorative small flask near title
                  Positioned(
                    bottom: -10,
                    right: constraints.maxWidth * 0.45,
                    child: Transform.translate(
                      offset: Offset(0, 3 * _controller.value),
                      child: const Icon(
                        Icons.science_outlined,
                        color: Colors.white12, // Subtler
                        size: 40, // Slightly smaller
                      ),
                    ),
                  ),

                  // Decorative Atom top left
                  Positioned(
                    top: 0,
                    left: 10,
                    child: Transform.translate(
                      offset: Offset(0, -4 * _controller.value),
                      child: const Icon(
                        Icons.blur_on,
                        color: Colors.white12, // Subtler
                        size: 32,
                      ),
                    ),
                  ),

                  // Decorative Molecule top right center
                  Positioned(
                    top: 10,
                    right: constraints.maxWidth * 0.35,
                    child: Transform.translate(
                      offset: Offset(0, 2 * _controller.value),
                      child: const Icon(
                        Icons.share,
                        color: Colors.white12, // Subtler
                        size: 24,
                      ),
                    ),
                  ),

                  // Decorative bubbles
                  Positioned(
                    top: 30,
                    left: constraints.maxWidth * 0.4,
                    child: Transform.translate(
                      offset: Offset(0, -5 * _controller.value),
                      child: const Icon(
                        Icons.bubble_chart,
                        color: Colors.white12, // Subtler
                        size: 28,
                      ),
                    ),
                  ),

                  // Main Content Layout
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 52, // ~52% width for text
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'What do you\nwant to do?',
                              style: AppTypography.screenTitle.copyWith(
                                color: const Color(0xFF002244),
                                fontSize: isMobile ? 28 : 34,
                                fontWeight: FontWeight.w900,
                                height: 1.15,
                                shadows: const [
                                  Shadow(
                                    color: Colors.white,
                                    offset: Offset(0, 1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.left,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWhite,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                'Tap a card to start',
                                style: TextStyle(
                                  color: AppColors.darkBlue,
                                  fontWeight: FontWeight.w800,
                                  fontSize: isMobile ? 13.5 : 16,
                                ),
                                textAlign: TextAlign.left,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 48, // ~48% width for artwork
                        child: Container(
                          constraints: BoxConstraints(
                            maxHeight: isMobile
                                ? 210
                                : 260, // Relaxed safety limit to use most of hero height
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
