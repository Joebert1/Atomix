import 'package:flutter/material.dart';

import '../../../../core/audio/audio_controller.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/element_chip.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/score_panel.dart';
import '../../widgets/state_views.dart';
import 'activity_gate.dart';

/// The Session 2 SIMULATE "Atom Counter Tool": the student types the number of
/// atoms of each element and checks the totals against the formula.
///
/// Every correct value is produced by the Chemistry Engine
/// ([SessionQuestion.correctCount]), so this renderer cannot drift from the
/// actual chemistry.
class AtomCounterView extends StatefulWidget {
  final AtomCounterPayload payload;
  final SessionController controller;

  const AtomCounterView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<AtomCounterView> createState() => _AtomCounterViewState();
}

class _AtomCounterViewState extends State<AtomCounterView> {
  final Map<String, TextEditingController> _inputs = {};
  int _index = 0;
  int _correct = 0;
  bool _checked = false;
  bool? _wasCorrect;

  List<MapEntry<String, int>> get _elements {
    final counts = widget.payload.questions[_index].substance.totalAtomCounts;
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return entries;
  }

  @override
  void dispose() {
    for (final c in _inputs.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _inputFor(String symbol) =>
      _inputs.putIfAbsent(symbol, () => TextEditingController());

  @override
  Widget build(BuildContext context) {
    final questions = widget.payload.questions;
    if (questions.isEmpty) {
      return const EmptyStateView(
        title: 'No formulas yet',
        message: 'This counter has nothing to count.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: ScoreRules(
        pointsPerItem: 5,
        maxScore: widget.payload.questions.length * 5,
      ),
      completed: (result) => ActivityCompleteView(
        title: 'Counter complete',
        result: result,
        message: 'Counting complete.',
        messageFor: (r) =>
            '${r.score.correct} of ${r.rules.itemCount} formulas counted '
            'correctly.',
        onRetry: _reset,
        onNext: widget.controller.isLastActivity
            ? null
            : widget.controller.next,
        nextLabel: 'Next Activity',
      ),
      active: _buildActive(),
    );
  }

  Widget _buildActive() {
    final questions = widget.payload.questions;
    final question = questions[_index];
    final entries = _elements;
    final total = question.substance.totalAtomCounts.values.fold<int>(
      0,
      (sum, v) => sum + v,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ProgressCounterPill(
                label: 'Formula ${_index + 1} of ${questions.length}',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(
              label: '$_correct correct',
              isPositive: true,
              showIcon: false,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            children: [
              Text(
                prettyFormula(question.substance.toString()),
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: AppColors.darkBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$total atoms in total',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
        if (widget.payload.subtitle.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.payload.subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 13,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                ElementChip(symbol: entry.key),
                const SizedBox(width: AppSpacing.sm),
                if (!_checked) ...[
                  _StepperMiniButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Decrease ${entry.key}',
                    onTap: () {
                      final cur = _typed(entry.key);
                      final next = cur <= 0 ? 0 : cur - 1;
                      _inputFor(entry.key).text = '$next';
                      AudioController.instance.playSfx(
                        SfxType.coefficientDecrease,
                      );
                      setState(() {});
                    },
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: TextField(
                    controller: _inputFor(entry.key),
                    enabled: !_checked,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.surfaceWhite.withValues(alpha: 0.96),
                      isDense: true,
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.divider,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.darkBlue,
                          width: 2,
                        ),
                      ),
                      hintText: 'atoms',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary.withValues(alpha: 0.7),
                      ),
                      suffixIcon: _checked
                          ? Icon(
                              entry.value == _typed(entry.key)
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: entry.value == _typed(entry.key)
                                  ? AppColors.success
                                  : AppColors.accentRed,
                            )
                          : null,
                    ),
                  ),
                ),
                if (!_checked) ...[
                  const SizedBox(width: 6),
                  _StepperMiniButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Increase ${entry.key}',
                    onTap: () {
                      final cur = _typed(entry.key);
                      final next = cur < 0 ? 1 : cur + 1;
                      _inputFor(entry.key).text = '$next';
                      AudioController.instance.playSfx(
                        SfxType.coefficientIncrease,
                      );
                      setState(() {});
                    },
                  ),
                ],
                if (_checked) ...[
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 34,
                    child: Text(
                      entry.value.toString(),
                      textAlign: TextAlign.right,
                      style: AppTypography.bodySecondary.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (!_checked)
          ElevatedButton.icon(
            onPressed: _check,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Check My Count'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          )
        else ...[
          FeedbackBanner(
            kind: _wasCorrect! ? FeedbackKind.correct : FeedbackKind.incorrect,
            message: _wasCorrect! ? 'Correct!' : 'Not quite!',
            explanation: question.explanation,
            actionLabel: _index == questions.length - 1
                ? 'See results'
                : 'Next formula',
            onAction: _advance,
          ),
          const SizedBox(height: AppSpacing.sm),
          ScoreChipRow(
            score: ScoreBreakdown(correct: _correct, pointsPerCorrect: 5),
          ),
        ],
      ],
    );
  }

  int _typed(String symbol) =>
      int.tryParse(_inputFor(symbol).text.trim()) ?? -1;

  void _check() {
    final allRight = _elements.every((e) => e.value == _typed(e.key));
    setState(() {
      _checked = true;
      _wasCorrect = allRight;
      if (allRight) _correct += 1;
    });
  }

  void _advance() {
    final questions = widget.payload.questions;
    if (_index == questions.length - 1) {
      widget.controller.recordResult(
        key: widget.controller.activityKey,
        score: _correct * 5,
      );
      setState(() {});
      return;
    }
    setState(() {
      _index += 1;
      _checked = false;
      _wasCorrect = null;
      for (final c in _inputs.values) {
        c.clear();
      }
    });
  }

  void _reset() {
    widget.controller.clearCurrentActivity();
    setState(() {
      _index = 0;
      _correct = 0;
      _checked = false;
      _wasCorrect = null;
      for (final c in _inputs.values) {
        c.clear();
      }
    });
  }
}

class _StepperMiniButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _StepperMiniButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.primaryBlue.withValues(alpha: 0.4),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Icon(icon, size: 20, color: AppColors.darkBlue),
          ),
        ),
      ),
    );
  }
}
