import 'package:flutter/material.dart';

import '../../../../core/audio/audio_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/session_content.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/element_chip.dart';

/// Compound definition for interactive exploration.
class _CompoundData {
  final String id;
  final String name;
  final String formula;
  final bool hasParentheses;
  final String polyatomicGroup;
  final int groupMultiplier;
  final Map<String, int> atomCounts;
  final String explanation;
  final String unpackedExplanation;

  const _CompoundData({
    required this.id,
    required this.name,
    required this.formula,
    required this.hasParentheses,
    this.polyatomicGroup = '',
    this.groupMultiplier = 1,
    required this.atomCounts,
    required this.explanation,
    required this.unpackedExplanation,
  });
}

const List<_CompoundData> _kCompounds = [
  _CompoundData(
    id: 'al2so43',
    name: 'Aluminium Sulphate',
    formula: 'Al\u2082(SO\u2084)\u2083',
    hasParentheses: true,
    polyatomicGroup: 'SO\u2084',
    groupMultiplier: 3,
    atomCounts: {'Al': 2, 'S': 3, 'O': 12},
    explanation:
        'Contains polyatomic sulphate ions (SO\u2084) enclosed in parentheses with a subscript 3 outside.',
    unpackedExplanation:
        'The subscript 3 outside multiplies everything inside: 3 \u00D7 1 S = 3 Sulphur, 3 \u00D7 4 O = 12 Oxygen. Subscript 2 on Al gives 2 Aluminium. Total: 2 + 3 + 12 = 17 atoms.',
  ),
  _CompoundData(
    id: 'caco3',
    name: 'Calcium Carbonate',
    formula: 'CaCO\u2083',
    hasParentheses: false,
    atomCounts: {'Ca': 1, 'C': 1, 'O': 3},
    explanation:
        'Three distinct elements without parentheses: Calcium (Ca), Carbon (C), and Oxygen (O).',
    unpackedExplanation:
        'No parentheses here. Each capital letter starts a new element: Ca = 1, C = 1, O = 3. Subscript 3 applies strictly to Oxygen. Total: 1 + 1 + 3 = 5 atoms.',
  ),
  _CompoundData(
    id: 'h2so4',
    name: 'Sulphuric Acid',
    formula: 'H\u2082SO\u2084',
    hasParentheses: false,
    atomCounts: {'H': 2, 'S': 1, 'O': 4},
    explanation:
        'Three elements forming a single sulphate acid unit without an external group multiplier.',
    unpackedExplanation:
        'Subscript 2 applies only to Hydrogen (2 H), no number on S means 1 Sulphur, and subscript 4 applies to Oxygen (4 O). Total: 2 + 1 + 4 = 7 atoms.',
  ),
];

/// Interactive compound expander (Session 2 & Session 3 EXPLORE, PDF pp. 5 & 8).
///
/// Students select compounds, unpack polyatomic groups enclosed in parentheses,
/// inspect constituent atom counts, and verify group multiplier math.
class CompoundExpandView extends StatefulWidget {
  final CompoundExpandBlock block;

  const CompoundExpandView({super.key, required this.block});

  @override
  State<CompoundExpandView> createState() => _CompoundExpandViewState();
}

class _CompoundExpandViewState extends State<CompoundExpandView> {
  int _selectedIndex = 0;
  bool _isUnpacked = false;
  String? _highlightedElement;

  _CompoundData get _current => _kCompounds[_selectedIndex];

  void _selectCompound(int index) {
    if (_selectedIndex == index) return;
    AudioController.instance.playSfx(SfxType.cardTap);
    setState(() {
      _selectedIndex = index;
      _isUnpacked = false;
      _highlightedElement = null;
    });
  }

  void _toggleUnpack() {
    AudioController.instance.playSfx(SfxType.buttonTap);
    setState(() {
      _isUnpacked = !_isUnpacked;
    });
  }

  int get _totalAtoms =>
      _current.atomCounts.values.fold<int>(0, (sum, count) => sum + count);

  @override
  Widget build(BuildContext context) {
    final compound = _current;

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
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with instructions
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hub_rounded,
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
                      'Interactive Compound Expander',
                      style: AppTypography.cardTitle.copyWith(fontSize: 16),
                    ),
                    Text(
                      'Select a compound and unpack its formula groups',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Compound Selection Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_kCompounds.length, (i) {
                final item = _kCompounds[i];
                final isSelected = _selectedIndex == i;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: item.name,
                    child: InkWell(
                      onTap: () => _selectCompound(i),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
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
                          prettyFormula(item.formula),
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
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Main Compound Display Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.backgroundWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              children: [
                Text(
                  compound.name,
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    prettyFormula(compound.formula),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkBlue,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  compound.explanation,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Parentheses Unpacking / Inspection Area
          if (compound.hasParentheses) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: _isUnpacked
                    ? AppColors.productBg
                    : const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isUnpacked
                      ? AppColors.success
                      : AppColors.accentYellow,
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isUnpacked
                                  ? Icons.visibility_rounded
                                  : Icons.touch_app_rounded,
                              size: 16,
                              color: _isUnpacked
                                  ? AppColors.success
                                  : const Color(0xFF8D6E63),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _isUnpacked
                                    ? 'Group Unpacked'
                                    : 'In Parentheses',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: _isUnpacked
                                      ? AppColors.successDark
                                      : const Color(0xFF5D4037),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextButton.icon(
                        onPressed: _toggleUnpack,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: Icon(
                          _isUnpacked
                              ? Icons.unfold_less_rounded
                              : Icons.unfold_more_rounded,
                          size: 15,
                          color: AppColors.darkBlue,
                        ),
                        label: Text(
                          _isUnpacked
                              ? 'Pack'
                              : 'Unpack (${compound.polyatomicGroup})\u2083',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_isUnpacked) ...[
                    const Divider(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: List.generate(compound.groupMultiplier, (idx) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.6),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            'Group ${idx + 1}: [ 1 S + 4 O ]',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.successDark,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: const [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.darkBlue,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No parentheses needed. Subscripts apply strictly to the single element immediately preceding them.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),

          // Constituent Atom Breakdown Grid
          Text(
            'Constituent Atom Inventory (Total: $_totalAtoms atoms)',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: compound.atomCounts.entries.map((entry) {
              final symbol = entry.key;
              final count = entry.value;
              final isHighlighted = _highlightedElement == symbol;

              return InkWell(
                onTap: () {
                  AudioController.instance.playSfx(SfxType.cardTap);
                  setState(() {
                    _highlightedElement = isHighlighted ? null : symbol;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? elementColor(symbol).withValues(alpha: 0.2)
                        : AppColors.backgroundWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isHighlighted
                          ? elementColor(symbol)
                          : AppColors.divider,
                      width: isHighlighted ? 2.0 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AtomSphere(symbol: symbol, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        '$symbol: ',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: isHighlighted
                              ? AppColors.darkBlue
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Verification & Takeaway Callout
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
            ),
            child: Text(
              compound.unpackedExplanation,
              style: AppTypography.caption.copyWith(
                height: 1.4,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
