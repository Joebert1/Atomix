import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../widgets/atomix_background.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_spacing.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _scienceIconOpacity;
  late Animation<double> _balanceIconOpacity;
  late Animation<double> _logoOpacity;
  late Animation<Offset> _logoSlide;
  late Animation<double> _taglineOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    // 0.0 - 0.2: Fade in Science Icon
    // 0.2 - 0.4: Hold
    // 0.4 - 0.5: Fade out Science Icon
    _scienceIconOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 20),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 50),
    ]).animate(_controller);

    // 0.4 - 0.5: Fade in Balance Icon
    // 0.5 - 0.7: Hold
    // 0.7 - 0.8: Fade out Balance Icon
    _balanceIconOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 40),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 10,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 20),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 20),
    ]).animate(_controller);

    // 0.7 - 0.9: Fade in and slide up Logo
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 0.9, curve: Curves.easeOut),
      ),
    );
    _logoSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.7, 0.9, curve: Curves.easeOut),
          ),
        );

    // 0.8 - 1.0: Fade in Tagline
    _taglineOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.8, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward().then((_) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AtomixBackground(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // Science Icon (Atoms/Reaction concept)
                  Opacity(
                    opacity: _scienceIconOpacity.value,
                    child: const Icon(
                      Icons.science_rounded,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),

                  // Balance Scale Icon
                  Opacity(
                    opacity: _balanceIconOpacity.value,
                    child: const Icon(
                      Icons.balance_rounded,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),

                  // Logo and Tagline
                  Opacity(
                    opacity: _logoOpacity.value,
                    child: SlideTransition(
                      position: _logoSlide,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/atomix_logo.png',
                            width: 220,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Opacity(
                            opacity: _taglineOpacity.value,
                            child: Text(
                              'Rearrange. Balance. Understand.',
                              style: AppTypography.sectionTitle.copyWith(
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
