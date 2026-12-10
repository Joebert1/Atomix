import 'package:flutter/material.dart';

import '../../../../core/audio/audio_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/session_content.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/element_chip.dart';

class _FormulaComparisonItem {
  final String label;
  final String formula;
  final String substanceName;
  final String nature;
  final int moleculeCount;
  final String changeType;
  final Color themeColor;
  final Map<String, int> atomCounts;
  final String calculation;
  final String takeaway;

  const _FormulaComparisonItem({
    required this.label,
    required this.formula,
    required this.substanceName,
    required this.nature,
    required this.moleculeCount,
    required this.changeType,
    required this.themeColor,
    required this.atomCounts,
    required this.calculation,
    required this.takeaway,
  });
}

const List<_FormulaComparisonItem> _kItems = [
  _FormulaComparisonItem(
    label: 'H\u2082O',
    formula: 'H\u2082O',
    substanceName: 'Water',
    nature: 'Harmless, drinkable liquid essential for life.',
    moleculeCount: 1,
    changeType: 'Base Formula (1 Molecule)',
    themeColor: AppColors.darkBlue,
    atomCounts: {'H': 2, 'O': 1},
    calculation: '1 molecule \u00D7 (2 H + 1 O) = 2 H + 1 O (3 atoms)',
    takeaway:
        'Standard formula unit. Subscript 2 applies strictly to Hydrogen. '
        'Oxygen has no subscript, meaning exactly 1 atom.',
  ),
  _FormulaComparisonItem(
    label: 'H\u2082O\u2082',
    formula: 'H\u2082O\u2082',
    substanceName: 'Hydrogen Peroxide',
    nature: 'Toxic antiseptic and bleaching agent. Do not drink!',
    moleculeCount: 1,
    changeType: 'Subscript Changed \u2192 New Substance!',
    themeColor: AppColors.accentRed,
    atomCounts: {'H': 2, 'O': 2},
    calculation: '1 molecule \u00D7 (2 H + 2 O) = 2 H + 2 O (4 atoms)',
    takeaway:
        'A subscript changes WHAT the substance is! Adding a subscript 2 to Oxygen '
        'turned safe water into a completely different, toxic compound. '
        'Subscripts must NEVER be changed when balancing!',
  ),
  _FormulaComparisonItem(
    label: '2H\u2082O',
    formula: '2H\u2082O',
    substanceName: 'Two Molecules of Water',
    nature: 'Still pure water! Identity is completely unchanged.',
    moleculeCount: 2,
    changeType: 'Coefficient Changed \u2192 More Quantity!',
    themeColor: Color(0xFF00796B),
    atomCounts: {'H': 4, 'O': 2},
    calculation: 'Coefficient 2 \u00D7 (2 H + 1 O) = 4 H + 2 O (6 atoms)',
    takeaway:
        'A coefficient changes HOW MUCH you have, NOT what it is! '
        '2H\u2082O simply means two separate, identical water molecules. '
        'Coefficients multiply every atom in the formula unit.',
  ),
];

/// Interactive Subscript vs Coefficient comparison view (Session 3 LEARN, PDF p. 7).
class SubscriptVsCoefficientView extends StatefulWidget {
  final SubscriptVsCoefficientBlock block;

  const SubscriptVsCoefficientView({super.key, required this.block});

  @override
  State<SubscriptVsCoefficientView> createState() =>
      _SubscriptVsCoefficientViewState();
}

class _SubscriptVsCoefficientViewState
    extends State<SubscriptVsCoefficientView> {
  int _selectedIndex = 0;

  _FormulaComparisonItem get _current => _kItems[_selectedIndex];

  void _select(int idx) {
    if (_selectedIndex == idx) return;
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      _selectedIndex = idx;
    });
  }

  int get _totalAtoms =>
      _current.atomCounts.values.fold<int>(0, (sum, c) => sum + c);

  @override
  Widget build(BuildContext context) {
    final item = _current;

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
                  Icons.compare_arrows_rounded,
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
                      'Subscript vs. Coefficient Tool',
                      style: AppTypography.cardTitle.copyWith(fontSize: 16),
                    ),
                    Text(
                      'Tap each formula to compare chemical identity & atom count',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Formula Tabs
          Row(
            children: List.generate(_kItems.length, (idx) {
              final isSelected = _selectedIndex == idx;
              final tabItem = _kItems[idx];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: idx < _kItems.length - 1 ? 6 : 0,
                  ),
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: tabItem.label,
                    child: InkWell(
                      onTap: () => _select(idx),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? tabItem.themeColor
                              : AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? tabItem.themeColor
                                : AppColors.divider,
                            width: isSelected ? 2.0 : 1.0,
                          ),
                        ),
                        child: Text(
                          prettyFormula(tabItem.formula),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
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

          // Display Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: item.themeColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: item.themeColor.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: item.themeColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.changeType,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${item.moleculeCount} ${item.moleculeCount == 1 ? "Molecule" : "Molecules"}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: item.themeColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    prettyFormula(item.formula),
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: item.themeColor,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                Text(
                  item.substanceName,
                  style: AppTypography.cardTitle.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.nature,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: item.themeColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Atom Counts Breakdown
          Text(
            'Atom Inventory (Total: $_totalAtoms atoms)',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Row(
            children: item.atomCounts.entries.map((e) {
              final sym = e.key;
              final count = e.value;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AtomSphere(symbol: sym, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '$sym: ',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: item.themeColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.calculation,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Takeaway Callout
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: item.themeColor.withValues(alpha: 0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_rounded, color: item.themeColor, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.takeaway,
                    style: AppTypography.caption.copyWith(
                      height: 1.4,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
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
