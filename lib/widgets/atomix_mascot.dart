import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class AtomixMascot extends StatefulWidget {
  final double height;

  const AtomixMascot({super.key, this.height = 120});

  @override
  State<AtomixMascot> createState() => _AtomixMascotState();
}

class _AtomixMascotState extends State<AtomixMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Placeholder for actual mascot illustration with subtle idle floating animation
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -5 * _controller.value),
          child: child,
        );
      },
      child: Container(
        height: widget.height,
        width: widget.height,
        decoration: BoxDecoration(
          color: AppColors.secondaryBlue,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(
          Icons.smart_toy_rounded, // Mascot placeholder instead of flask
          color: AppColors.surfaceWhite,
          size: widget.height * 0.6,
        ),
      ),
    );
  }
}
