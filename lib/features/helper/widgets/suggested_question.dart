import 'package:flutter/material.dart';
import '../../../widgets/atomix_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';

class AtomixSuggestedQuestion extends StatelessWidget {
  final String question;
  final VoidCallback onTap;

  const AtomixSuggestedQuestion({
    super.key,
    required this.question,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AtomixCard(
        onTap: onTap,
        child: Row(
          children: [
            const Icon(
              Icons.chat_bubble_outline_rounded,
              color: AppColors.primaryBlue,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                question,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.divider,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
