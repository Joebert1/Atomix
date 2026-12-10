import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';

/// One selectable difficulty tier.
///
/// Deliberately decoupled from any particular `Difficulty` enum: the project
/// already defines one per feature, so this takes a plain id and lets the
/// caller adapt whatever enum it uses.
class DifficultyOption {
  final String id;
  final String label;
  final String blurb;
  final IconData icon;
  final Color color;
  final int stars;

  const DifficultyOption({
    required this.id,
    required this.label,
    required this.blurb,
    required this.icon,
    required this.color,
    this.stars = 1,
  });
}

/// The three tiers named in the source: Easy, Medium, Hard.
const List<DifficultyOption> sessionDifficultyOptions = [
  DifficultyOption(
    id: 'easy',
    label: 'Easy',
    blurb: 'One or two elements',
    icon: Icons.eco_rounded,
    color: AppColors.success,
    stars: 1,
  ),
  DifficultyOption(
    id: 'medium',
    label: 'Medium',
    blurb: 'Two or more elements',
    icon: Icons.star_rounded,
    color: AppColors.accentYellow,
    stars: 2,
  ),
  DifficultyOption(
    id: 'hard',
    label: 'Hard',
    blurb: 'Several compounds',
    icon: Icons.workspace_premium_rounded,
    color: AppColors.accentRed,
    stars: 3,
  ),
];

/// The three tiers named in Session 6: Beginner, Intermediate, Advanced (PDF p. 29).
const List<DifficultyOption> session6DifficultyOptions = [
  DifficultyOption(
    id: 'easy',
    label: 'Beginner',
    blurb: 'Basic 2-element equations',
    icon: Icons.eco_rounded,
    color: AppColors.success,
    stars: 1,
  ),
  DifficultyOption(
    id: 'medium',
    label: 'Intermediate',
    blurb: 'Multiple elements',
    icon: Icons.star_rounded,
    color: AppColors.accentYellow,
    stars: 2,
  ),
  DifficultyOption(
    id: 'hard',
    label: 'Advanced',
    blurb: 'Polyatomic ions & coefficients',
    icon: Icons.workspace_premium_rounded,
    color: AppColors.accentRed,
    stars: 3,
  ),
];

/// Easy / Medium / Hard chooser.
///
/// Based on the "Select Difficulty Level" references V-09 (PDF page 19, star
/// count per tier) and V-24 (PDF page 30, icon per tier).
class DifficultySelector extends StatelessWidget {
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final List<DifficultyOption> options;
  final bool compact;

  const DifficultySelector({
    super.key,
    required this.selectedId,
    required this.onSelected,
    this.options = sessionDifficultyOptions,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Row(
        children: [
          for (final option in options) ...[
            Expanded(
              child: _CompactChip(
                option: option,
                onTap: () => onSelected(option.id),
                isSelected: selectedId == option.id,
              ),
            ),
            if (option != options.last) const SizedBox(width: AppSpacing.sm),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Banner(text: 'Select Difficulty Level'),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    Expanded(
                      child: _LargeTile(
                        option: options[i],
                        isSelected: selectedId == options[i].id,
                        onTap: () => onSelected(options[i].id),
                      ),
                    ),
                    if (i != options.length - 1)
                      const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final String text;
  const _Banner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            size: 16,
            color: Color(0xFFC48800),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: AppTypography.cardTitle.copyWith(
                fontSize: 16,
                color: AppColors.darkBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LargeTile extends StatelessWidget {
  final DifficultyOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _LargeTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isYellow = option.color == AppColors.accentYellow;
    final selectedFg = isYellow ? AppColors.textNavy : Colors.white;
    final starColor = isYellow ? const Color(0xFFC48800) : option.color;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${option.label} difficulty',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected
                ? option.color
                : AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? (isYellow ? AppColors.amberText : option.color)
                  : option.color.withValues(alpha: 0.5),
              width: isSelected ? 2.5 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.15 : 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isYellow
                            ? Colors.black.withValues(alpha: 0.12)
                            : Colors.white.withValues(alpha: 0.3))
                      : option.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  option.icon,
                  color: isSelected ? selectedFg : option.color,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < option.stars; i++)
                    Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: isSelected ? selectedFg : starColor,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                option.label,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: isSelected ? selectedFg : AppColors.textPrimary,
                ),
              ),
              Text(
                option.blurb,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? selectedFg.withValues(alpha: 0.95)
                      : AppColors.textPrimary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactChip extends StatelessWidget {
  final DifficultyOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _CompactChip({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isYellow = option.color == AppColors.accentYellow;
    final selectedFg = isYellow ? AppColors.textNavy : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? option.color
              : AppColors.surfaceWhite.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? (isYellow ? AppColors.amberText : option.color)
                : option.color.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.12 : 0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          option.label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: isSelected ? selectedFg : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
