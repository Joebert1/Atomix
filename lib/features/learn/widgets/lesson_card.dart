import 'package:flutter/material.dart';
import '../../../widgets/atomix_card.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';

class AtomixLessonCard extends StatelessWidget {
  final int number;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isCompleted;

  const AtomixLessonCard({
    super.key,
    required this.number,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context) {
    const vibrantColors = [
      Color(0xFF1565C0), // Session 1: Deep Blue (5.9:1)
      Color(0xFF00796B), // Session 2: Deep Teal (5.2:1)
      Color(0xFF6A1B9A), // Session 3: Deep Purple (7.5:1)
      Color(0xFF283593), // Session 4: Deep Indigo (9.1:1)
      Color(0xFF00695C), // Session 5: Pine Teal (6.0:1)
      Color(0xFF0277BD), // Session 6: Cerulean Navy (5.3:1)
      Color(0xFF7B1FA2), // Session 7: Rich Violet (6.2:1)
      Color(0xFF1B5E20), // Session 8: Forest Green (6.8:1)
      Color(0xFFB26A00), // Session 9: Rich Amber (5.0:1)
      Color(0xFF004D80), // Session 10: Midnight Navy (8.4:1)
    ];

    final icons = [
      Icons.science_rounded,
      Icons.bubble_chart_rounded,
      Icons.functions_rounded,
      Icons.balance_rounded,
      Icons.grid_view_rounded,
      Icons.architecture_rounded,
      Icons.biotech_rounded,
      Icons.model_training_rounded,
      Icons.local_fire_department_rounded,
      Icons.lightbulb_rounded,
    ];

    final index = (number - 1) % vibrantColors.length;
    final color = vibrantColors[index];
    final icon = icons[index];
    final category = number <= 3
        ? 'BASICS'
        : number <= 7
        ? 'INTERMEDIATE'
        : 'ADVANCED';

    return AtomixCard(
      onTap: onTap,
      borderColor: color.withValues(alpha: 0.35),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isCompleted ? const Color(0xFF1B5E20) : color,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: (isCompleted ? const Color(0xFF1B5E20) : color)
                      .withValues(alpha: 0.28),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: isCompleted
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 32)
                : Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1FA),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFB0D2F0)),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Color(0xFF003E7E),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: const Color(0xFF002040),
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTypography.caption.copyWith(
                      color: const Color(0xFF2C4A6F),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(icon, color: color, size: 34),
          const SizedBox(width: AppSpacing.xs),
          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF005CB2),
            size: 22,
          ),
        ],
      ),
    );
  }
}
