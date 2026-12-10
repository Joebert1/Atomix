import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';

class AtomixProgressSummary extends StatelessWidget {
  final VoidCallback onTap;
  final int mastery;
  final int points;
  final int stars;

  const AtomixProgressSummary({
    super.key,
    required this.onTap,
    required this.mastery,
    required this.points,
    required this.stars,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: _buildMiniCard(
              'Mastery',
              mastery,
              '🎯',
              AppColors.darkBlue,
              isPercent: true,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _buildMiniCard('Points', points, '⚡', AppColors.amberText),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _buildMiniCard('Stars', stars, '⭐', AppColors.accentRed),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard(
    String label,
    int value,
    String icon,
    Color color, {
    bool isPercent = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: AppSpacing.xs),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Text(
                '${val.toInt()}${isPercent ? '%' : ''}',
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              );
            },
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
