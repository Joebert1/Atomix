import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/audio/audio_controller.dart';
import '../../sessions/utils/chemistry_text.dart';

class AtomixCoefficientControl extends StatelessWidget {
  final int value;
  final String formula;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const AtomixCoefficientControl({
    super.key,
    required this.value,
    required this.formula,
    this.onIncrement,
    this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final cleanFormula = prettyFormula(formula);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Decrement
        Semantics(
          button: true,
          enabled: onDecrement != null,
          label: 'Decrease coefficient for $cleanFormula',
          child: Tooltip(
            message: 'Decrease coefficient for $cleanFormula',
            child: InkWell(
              onTap: onDecrement != null
                  ? () {
                      HapticFeedback.selectionClick();
                      AudioController.instance.playSfx(SfxType.coefficientDecrease);
                      onDecrement!();
                    }
                  : null,
              borderRadius: BorderRadius.circular(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: onDecrement != null
                          ? AppColors.divider
                          : AppColors.divider.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.textSecondary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Icon(
                      Icons.remove_rounded,
                      size: 20,
                      color: onDecrement != null
                          ? AppColors.textPrimary
                          : AppColors.disabled,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),

        // Coefficient
        Container(
          width: 40,
          alignment: Alignment.center,
          child: Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.darkBlue,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),

        // Increment
        Semantics(
          button: true,
          enabled: onIncrement != null,
          label: 'Increase coefficient for $cleanFormula',
          child: Tooltip(
            message: 'Increase coefficient for $cleanFormula',
            child: InkWell(
              onTap: onIncrement != null
                  ? () {
                      HapticFeedback.selectionClick();
                      AudioController.instance.playSfx(SfxType.coefficientIncrease);
                      onIncrement!();
                    }
                  : null,
              borderRadius: BorderRadius.circular(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                child: Center(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: onIncrement != null
                          ? AppColors.primaryBlue.withValues(alpha: 0.14)
                          : AppColors.divider.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: onIncrement != null
                            ? AppColors.primaryBlue.withValues(alpha: 0.3)
                            : AppColors.divider,
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: onIncrement != null
                          ? AppColors.darkBlue
                          : AppColors.disabled,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),

        // Formula
        Text(
          cleanFormula,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textNavy,
          ),
        ),
      ],
    );
  }
}
