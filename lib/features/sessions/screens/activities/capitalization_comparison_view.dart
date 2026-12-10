import 'package:flutter/material.dart';

import '../../../../core/audio/audio_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/session_content.dart';

class _CapitalizationItem {
  final String notation;
  final bool isCorrectSymbol;
  final String status;
  final String substanceName;
  final String elementOrCompound;
  final String ruleExplanation;
  final Color statusColor;

  const _CapitalizationItem({
    required this.notation,
    required this.isCorrectSymbol,
    required this.status,
    required this.substanceName,
    required this.elementOrCompound,
    required this.ruleExplanation,
    required this.statusColor,
  });
}

class _CapitalizationPair {
  final String title;
  final String prompt;
  final List<_CapitalizationItem> options;

  const _CapitalizationPair({
    required this.title,
    required this.prompt,
    required this.options,
  });
}

const List<_CapitalizationPair> _kPairs = [
  _CapitalizationPair(
    title: 'Na vs NA',
    prompt: 'Tap each notation to see how capitalization changes meaning:',
    options: [
      _CapitalizationItem(
        notation: 'Na',
        isCorrectSymbol: true,
        status: '✓ Correct Element Symbol',
        substanceName: 'Sodium (Natrium)',
        elementOrCompound: 'Single Element (Atomic Number 11)',
        ruleExplanation:
            'The first letter is ALWAYS capitalized, and the second letter is ALWAYS lowercase. '
            'Na represents the pure metal Sodium (from Latin Natrium).',
        statusColor: AppColors.success,
      ),
      _CapitalizationItem(
        notation: 'NA',
        isCorrectSymbol: false,
        status: '✗ Invalid Chemical Symbol',
        substanceName: 'Non-existent / Malformed',
        elementOrCompound: 'Syntax Error',
        ruleExplanation:
            'A capital letter ALWAYS marks the start of a new element. '
            'Writing NA would indicate Nitrogen (N) bonded to an element "A" — but no element "A" exists in chemistry!',
        statusColor: AppColors.accentRed,
      ),
    ],
  ),
  _CapitalizationPair(
    title: 'Co vs CO',
    prompt: 'Tap each notation to see an element turn into a compound:',
    options: [
      _CapitalizationItem(
        notation: 'Co',
        isCorrectSymbol: true,
        status: '✓ Element Symbol',
        substanceName: 'Cobalt',
        elementOrCompound: 'Single Element (Atomic Number 27)',
        ruleExplanation:
            'Capital C with lowercase o represents Cobalt, a magnetic transition metal. '
            'Because "o" is lowercase, it belongs to the same element.',
        statusColor: AppColors.success,
      ),
      _CapitalizationItem(
        notation: 'CO',
        isCorrectSymbol: false,
        status: '⚠️ Chemical Compound (Not an Element)',
        substanceName: 'Carbon Monoxide',
        elementOrCompound: 'Compound Molecule (C + O)',
        ruleExplanation:
            'Both letters are capitalized! C = Carbon, O = Oxygen. '
            'This is a toxic gas compound, NOT the element Cobalt. Capitalization completely changes the substance!',
        statusColor: Color(0xFFD84315),
      ),
    ],
  ),
];

/// Interactive capitalization rules demonstration (Session 1 LEARN, PDF p. 1).
class CapitalizationComparisonView extends StatefulWidget {
  final CapitalizationComparisonBlock block;

  const CapitalizationComparisonView({super.key, required this.block});

  @override
  State<CapitalizationComparisonView> createState() =>
      _CapitalizationComparisonViewState();
}

class _CapitalizationComparisonViewState
    extends State<CapitalizationComparisonView> {
  int _pairIndex = 0;
  int _optionIndex = 0;

  _CapitalizationPair get _currentPair => _kPairs[_pairIndex];
  _CapitalizationItem get _selectedItem => _currentPair.options[_optionIndex];

  void _selectPair(int idx) {
    if (_pairIndex == idx) return;
    AudioController.instance.playSfx(SfxType.cardTap);
    setState(() {
      _pairIndex = idx;
      _optionIndex = 0;
    });
  }

  void _selectOption(int idx) {
    if (_optionIndex == idx) return;
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      _optionIndex = idx;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pair = _currentPair;
    final item = _selectedItem;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.text_fields_rounded,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Capitalization Rule Explorer',
                      style: AppTypography.cardTitle.copyWith(fontSize: 16),
                    ),
                    Text(
                      'Why lowercase vs uppercase matters in chemistry',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Pair Tabs
          Row(
            children: List.generate(_kPairs.length, (idx) {
              final isSelected = _pairIndex == idx;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: idx == 0 ? AppSpacing.sm : 0,
                    left: idx == 1 ? AppSpacing.sm : 0,
                  ),
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: _kPairs[idx].title,
                    child: InkWell(
                      onTap: () => _selectPair(idx),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.darkBlue
                              : AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.darkBlue
                                : AppColors.divider,
                            width: isSelected ? 1.8 : 1.0,
                          ),
                        ),
                        child: Text(
                          _kPairs[idx].title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),

          Text(
            pair.prompt,
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          // Option Comparison Buttons
          Row(
            children: List.generate(pair.options.length, (optIdx) {
              final opt = pair.options[optIdx];
              final isChosen = _optionIndex == optIdx;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: optIdx == 0 ? AppSpacing.sm : 0,
                    left: optIdx == 1 ? AppSpacing.sm : 0,
                  ),
                  child: Semantics(
                    button: true,
                    selected: isChosen,
                    label: 'Inspect notation ${opt.notation}',
                    child: InkWell(
                      onTap: () => _selectOption(optIdx),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isChosen
                              ? opt.statusColor.withValues(alpha: 0.15)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isChosen
                                ? opt.statusColor
                                : AppColors.divider,
                            width: isChosen ? 2.2 : 1.2,
                          ),
                        ),
                        child: Text(
                          opt.notation,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: isChosen
                                ? opt.statusColor
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),

          // Feedback & Explanation Card
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: item.statusColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: item.statusColor.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      item.isCorrectSymbol
                          ? Icons.check_circle_rounded
                          : Icons.error_rounded,
                      color: item.statusColor,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.status,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: item.statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${item.substanceName} — ${item.elementOrCompound}',
                  style: AppTypography.cardTitle.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  item.ruleExplanation,
                  style: AppTypography.body.copyWith(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
