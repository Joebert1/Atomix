import 'package:flutter/material.dart';

import '../../../../chemistry/models/substance.dart';
import '../../../../core/audio/audio_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/fade_in_slide.dart';
import '../../models/session_content.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/element_chip.dart';
import 'atomic_structure_view.dart';
import 'balance_stage_view.dart';
import 'capitalization_comparison_view.dart';
import 'compound_expand_view.dart';
import 'molecule_stage_view.dart';
import 'reaction_transition_view.dart';
import 'subscript_vs_coefficient_view.dart';

/// Renders [LessonBlock] content — the LEARN step of every session.
class LessonActivityView extends StatelessWidget {
  final List<LessonBlock> blocks;

  const LessonActivityView({super.key, required this.blocks});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++)
          FadeInSlide(
            key: ValueKey('block_$i'),
            delay: Duration(milliseconds: (30 * i).clamp(0, 300)),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _BlockView(block: blocks[i]),
            ),
          ),
      ],
    );
  }
}

class _BlockView extends StatelessWidget {
  final LessonBlock block;
  const _BlockView({required this.block});

  @override
  Widget build(BuildContext context) {
    return switch (block) {
      HeadingBlock(:final text) => _Heading(text: text),
      ParagraphBlock(:final text) => _ParagraphCard(text: text),
      CalloutBlock(:final title, :final text, :final tone) => _Callout(
        title: title,
        text: text,
        tone: tone,
      ),
      BulletsBlock(:final items) => _Bullets(items: items),
      FormulaBlock(:final substance, :final caption) => _FormulaCard(
        formula: substance.toString(),
        caption: caption,
      ),
      AtomBreakdownBlock(:final substance, :final caption) => _BreakdownCard(
        substance: substance,
        caption: caption,
      ),
      ExampleBlock(:final title, :final formula, :final note) => _ExampleCard(
        title: title,
        formula: formula,
        note: note,
      ),
      MoleculeReactionBlock() => MoleculeStageView(
        block: block as MoleculeReactionBlock,
      ),
      BalanceScaleStageBlock() => BalanceScaleStageView(
        block: block as BalanceScaleStageBlock,
      ),
      ReactionTransitionBlock() => ReactionTransitionView(
        block: block as ReactionTransitionBlock,
      ),
      ReferenceTableBlock() => _ReferenceTable(
        table: block as ReferenceTableBlock,
      ),
      CompoundExpandBlock() => CompoundExpandView(
        block: block as CompoundExpandBlock,
      ),
      CapitalizationComparisonBlock() => CapitalizationComparisonView(
        block: block as CapitalizationComparisonBlock,
      ),
      AtomicStructureBlock() => const AtomicStructureView(),
      SubscriptVsCoefficientBlock() => SubscriptVsCoefficientView(
        block: block as SubscriptVsCoefficientBlock,
      ),
      QuestionsBlock(:final questions) => _Bullets(items: questions),
    };
  }
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.darkBlue,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.sectionTitle.copyWith(
          color: Colors.white,
          fontSize: 17,
        ),
      ),
    );
  }
}

class _ParagraphCard extends StatelessWidget {
  final String text;
  const _ParagraphCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: AppTypography.body.copyWith(
          color: AppColors.textPrimary,
          fontSize: 15.5,
          height: 1.45,
        ),
      ),
    );
  }
}

class _Callout extends StatelessWidget {
  final String title;
  final String text;
  final CalloutTone tone;

  const _Callout({required this.title, required this.text, required this.tone});

  @override
  Widget build(BuildContext context) {
    final (
      Color background,
      Color border,
      Color accent,
      IconData icon,
    ) = switch (tone) {
      CalloutTone.info => (
        Color.alphaBlend(
          AppColors.primaryBlue.withValues(alpha: 0.10),
          Colors.white,
        ),
        AppColors.primaryBlue.withValues(alpha: 0.5),
        AppColors.darkBlue,
        Icons.info_rounded,
      ),
      CalloutTone.success => (
        Color.alphaBlend(
          AppColors.success.withValues(alpha: 0.12),
          Colors.white,
        ),
        const Color(0xFF2E7D32),
        const Color(0xFF1B5E20),
        Icons.check_circle_rounded,
      ),
      CalloutTone.warning => (
        Color.alphaBlend(
          AppColors.accentYellow.withValues(alpha: 0.16),
          Colors.white,
        ),
        const Color(0xFFE65100),
        const Color(0xFF7A5000),
        Icons.warning_rounded,
      ),
      CalloutTone.danger => (
        Color.alphaBlend(
          AppColors.accentRed.withValues(alpha: 0.10),
          Colors.white,
        ),
        AppColors.accentRed,
        const Color(0xFFB71C1C),
        Icons.dangerous_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: accent,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            style: AppTypography.body.copyWith(
              color: AppColors.textPrimary,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  final List<String> items;
  const _Bullets({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i < items.length - 1 ? AppSpacing.sm : 0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: AppColors.darkBlue,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      items[i],
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        height: 1.4,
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

/// Big centred chemical formula (PDF reference: formula banner).
class _FormulaCard extends StatelessWidget {
  final String formula;
  final String caption;

  const _FormulaCard({required this.formula, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          FittedBox(
            child: Text(
              prettyFormula(formula),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w900,
                color: AppColors.darkBlue,
              ),
            ),
          ),
          if (caption.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Formula plus an element-by-element atom inventory (Session 2 / Session 3).
class _BreakdownCard extends StatefulWidget {
  final Substance substance;
  final String caption;

  const _BreakdownCard({required this.substance, required this.caption});

  @override
  State<_BreakdownCard> createState() => _BreakdownCardState();
}

class _BreakdownCardState extends State<_BreakdownCard> {
  String? _selectedSymbol;

  @override
  Widget build(BuildContext context) {
    final counts = widget.substance.totalAtomCounts;
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });

    final total = counts.values.fold<int>(0, (sum, v) => sum + v);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.caption.isNotEmpty) ...[
            Text(
              widget.caption,
              textAlign: TextAlign.center,
              style: AppTypography.cardTitle.copyWith(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          FittedBox(
            child: Text(
              prettyFormula(widget.substance.toString()),
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: AppColors.darkBlue,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    AudioController.instance.playSfx(SfxType.cardTap);
                    setState(() {
                      _selectedSymbol = _selectedSymbol == entry.key
                          ? null
                          : entry.key;
                    });
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedSymbol == entry.key
                          ? elementColor(entry.key).withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        ElementChip(symbol: entry.key),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            entry.key,
                            style: AppTypography.bodySecondary.copyWith(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${entry.value}',
                          style: AppTypography.cardTitle.copyWith(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_selectedSymbol != null) ...[
            Container(
              margin: const EdgeInsets.only(top: 4, bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: elementColor(_selectedSymbol!).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: elementColor(_selectedSymbol!).withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                '$_selectedSymbol accounts for ${counts[_selectedSymbol]} of $total total atoms (${((counts[_selectedSymbol]! / total) * 100).toStringAsFixed(0)}%).',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total atoms', style: AppTypography.body),
              Text(
                '$total',
                style: AppTypography.cardTitle.copyWith(
                  color: AppColors.accentRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatefulWidget {
  final String title;
  final String formula;
  final String note;

  const _ExampleCard({
    required this.title,
    required this.formula,
    required this.note,
  });

  @override
  State<_ExampleCard> createState() => _ExampleCardState();
}

class _ExampleCardState extends State<_ExampleCard> {
  bool _isHighlighted = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          AudioController.instance.playSfx(SfxType.cardTap);
          setState(() => _isHighlighted = !_isHighlighted);
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: _isHighlighted
                ? Color.alphaBlend(
                    AppColors.primaryBlue.withValues(alpha: 0.08),
                    AppColors.surfaceWhite,
                  )
                : AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHighlighted
                  ? AppColors.primaryBlue
                  : AppColors.primaryBlue.withValues(alpha: 0.25),
              width: _isHighlighted ? 2.0 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHighlighted
                    ? AppColors.primaryBlue.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: _isHighlighted ? 12 : 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.science_rounded,
                    color: AppColors.primaryBlue,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(widget.title, style: AppTypography.cardTitle),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _isHighlighted ? 'Focused' : 'Tap to focus',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              FittedBox(
                child: Text(
                  widget.formula,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppColors.darkBlue,
                  ),
                ),
              ),
              if (widget.note.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F7FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.darkBlue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.note,
                          style: AppTypography.bodySecondary.copyWith(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferenceTable extends StatelessWidget {
  final ReferenceTableBlock table;
  const _ReferenceTable({required this.table});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    table.leftHeader,
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkBlue,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Text(
                    table.rightHeader,
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkBlue,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final row in table.rows)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.divider.withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (row.label != null)
                    SizedBox(
                      width: 22,
                      child: Text(
                        row.label!,
                        style: AppTypography.caption.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      row.left,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(
                      row.right,
                      style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (table.footnote != null)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: Color.alphaBlend(
                  AppColors.success.withValues(alpha: 0.15),
                  Colors.white,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: Text(
                table.footnote!,
                style: AppTypography.caption.copyWith(
                  color: AppColors.successDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
