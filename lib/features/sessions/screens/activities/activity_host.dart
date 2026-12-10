import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/activity_payloads.dart';
import '../../models/tpi_session.dart';
import '../../state/session_controller.dart';
import '../../widgets/equation_banner.dart';
import 'activity_gate.dart';
import 'atom_counter_view.dart';
import 'balance_sim_view.dart';
import 'classify_activity_view.dart';
import 'formula_build_view.dart';
import 'game_views.dart';
import 'lesson_activity_view.dart';
import 'quiz_view.dart';
import 'rearrange_view.dart';
import 'session_one_views.dart';

/// Chooses the interactive renderer for an activity's typed payload.
class ActivityHost extends StatelessWidget {
  final SessionActivity activity;
  final SessionController controller;

  const ActivityHost({
    super.key,
    required this.activity,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ActivityHeader(activity: activity),
        const SizedBox(height: AppSpacing.md),
        _buildBody(),
      ],
    );
  }

  Widget _buildBody() {
    final payload = activity.payload;

    return switch (payload) {
      LessonPayload(:final blocks) => LearnActivityGate(
        controller: controller,
        title: 'Lesson read',
        message: 'You have completed the ${activity.title} lesson.',
        content: LessonActivityView(blocks: blocks),
      ),
      RevealCardsPayload cards => RevealCardsView(
        payload: cards,
        controller: controller,
      ),
      GuidedBalancePayload guided => GuidedBalanceView(
        payload: guided,
        controller: controller,
      ),
      SymbolBrowsePayload browse => SymbolBrowseView(
        payload: browse,
        controller: controller,
      ),
      AtomBuilderPayload builder => AtomBuilderView(
        payload: builder,
        controller: controller,
      ),
      MatchGamePayload game => MatchGameView(
        payload: game,
        controller: controller,
      ),
      AtomCounterPayload counter => AtomCounterView(
        payload: counter,
        controller: controller,
      ),
      ClaimGamePayload claims => ClaimGameView(
        payload: claims,
        controller: controller,
      ),
      FormulaBuildPayload build => FormulaBuildView(
        payload: build,
        controller: controller,
      ),
      QuizPayload quiz => QuizView(payload: quiz, controller: controller),
      ReactionBenchPayload bench => ReactionBenchView(
        payload: bench,
        controller: controller,
      ),
      RearrangePayload rearrange => RearrangeView(
        payload: rearrange,
        controller: controller,
      ),
      ClassifyPayload classify => ClassifyActivityView(
        payload: classify,
        controller: controller,
      ),
      BalanceSimPayload balance => BalanceSimView(
        payload: balance,
        controller: controller,
      ),
    };
  }
}

/// The banner above every activity: LEARN / EXPLORE / SIMULATE / PLAY.
class _ActivityHeader extends StatelessWidget {
  final SessionActivity activity;
  const _ActivityHeader({required this.activity});

  (int, IconData, String, Color, Color, Color) _getStageInfo(
    ActivityKind kind,
  ) {
    switch (kind) {
      case ActivityKind.learn:
        return (
          1,
          Icons.menu_book_rounded,
          'LEARN',
          const Color(0xFFE1F5FE),
          const Color(0xFF81D4FA),
          const Color(0xFF004D80),
        );
      case ActivityKind.explore:
        return (
          2,
          Icons.explore_rounded,
          'EXPLORE',
          const Color(0xFFE0F2F1),
          const Color(0xFF80CBC4),
          const Color(0xFF004D40),
        );
      case ActivityKind.simulate:
        return (
          3,
          Icons.biotech_rounded,
          'SIMULATE',
          const Color(0xFFEDE7F6),
          const Color(0xFFB39DDB),
          const Color(0xFF311B92),
        );
      case ActivityKind.play:
        return (
          4,
          Icons.sports_esports_rounded,
          'PLAY',
          const Color(0xFFFFF8E1),
          const Color(0xFFFFD54F),
          const Color(0xFF7F4F00),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (stageNum, stageIcon, stageName, pillBg, pillBorder, pillFg) =
        _getStageInfo(activity.kind);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.darkBlue,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: pillBorder, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(stageIcon, size: 16, color: pillFg),
                  const SizedBox(width: 6),
                  Text(
                    'STAGE $stageNum: $stageName',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: pillFg,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            activity.title,
            style: AppTypography.cardTitle.copyWith(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              height: 1.22,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            activity.instruction,
            style: AppTypography.body.copyWith(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tap-to-reveal learning cards (Session 8 LEARN).
class RevealCardsView extends StatefulWidget {
  final RevealCardsPayload payload;
  final SessionController controller;

  const RevealCardsView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<RevealCardsView> createState() => _RevealCardsViewState();
}

class _RevealCardsViewState extends State<RevealCardsView> {
  final Set<int> _revealed = {};

  @override
  Widget build(BuildContext context) {
    final cards = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.payload.cards.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _RevealCard(
              card: widget.payload.cards[i],
              isRevealed: _revealed.contains(i),
              onTap: () => setState(() {
                if (!_revealed.add(i)) _revealed.remove(i);
              }),
            ),
          ),
        if (widget.payload.showAtomCountEquation case final equation?) ...[
          const SizedBox(height: AppSpacing.sm),
          AtomCountComparison(equation: equation, title: 'Show Atom Count'),
        ],
      ],
    );

    // The source scores LEARN here with a Knowledge Check, so completion is
    // recorded by the quiz rather than by a read-confirmation button.
    final check = widget.payload.knowledgeCheck;
    if (check != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          cards,
          KnowledgeCheckSection(payload: check, controller: widget.controller),
        ],
      );
    }

    return LearnActivityGate(
      controller: widget.controller,
      title: 'Cards reviewed',
      message: 'You have completed this learning step.',
      content: cards,
    );
  }
}

/// The "Knowledge Check" block the source places at the end of Session 8 and
/// Session 9 LEARN, scored 5 points per item for a maximum of 25.
class KnowledgeCheckSection extends StatelessWidget {
  final QuizPayload payload;
  final SessionController controller;

  const KnowledgeCheckSection({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Knowledge Check',
          style: AppTypography.sectionTitle.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Each correct answer earns 5 points, for a maximum of 25 points.',
          style: AppTypography.caption.copyWith(
            color: Colors.white.withValues(alpha: 0.95),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        QuizView(payload: payload, controller: controller),
      ],
    );
  }
}

class _RevealCard extends StatelessWidget {
  final RevealCard card;
  final bool isRevealed;
  final VoidCallback onTap;

  const _RevealCard({
    required this.card,
    required this.isRevealed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRevealed
              ? AppColors.primaryBlue
              : AppColors.divider.withValues(alpha: 0.6),
          width: isRevealed ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(card.title, style: AppTypography.cardTitle),
                    ),
                    Icon(
                      isRevealed
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.touch_app_rounded,
                      color: AppColors.primaryBlue,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 220),
                  crossFadeState: isRevealed
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: Text(
                    'Tap to reveal the definition.',
                    style: AppTypography.caption.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(card.definition, style: AppTypography.body),
                      if (card.exampleFormula.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          card.exampleFormula,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.darkBlue,
                          ),
                        ),
                      ],
                      if (card.exampleCaption.isNotEmpty)
                        Text(card.exampleCaption, style: AppTypography.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Step-by-step guided walk-through (Session 9 LEARN).
class GuidedBalanceView extends StatefulWidget {
  final GuidedBalancePayload payload;
  final SessionController controller;

  const GuidedBalanceView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<GuidedBalanceView> createState() => _GuidedBalanceViewState();
}

class _GuidedBalanceViewState extends State<GuidedBalanceView> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final payload = widget.payload;
    final isLast = _step >= payload.steps.length - 1;
    final step = payload.steps[_step];

    return _buildWalkthrough(payload, step, isLast);
  }

  Widget _buildWalkthrough(
    GuidedBalancePayload payload,
    GuidedStep step,
    bool isLast,
  ) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(step.instruction, style: AppTypography.body),
              const SizedBox(height: AppSpacing.md),
              EquationBanner(
                equation: payload.equation,
                coefficients: step.coefficients,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(step.note, style: AppTypography.caption),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.success.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          child: Text(
            payload.verification,
            textAlign: TextAlign.center,
            style: AppTypography.bodySecondary.copyWith(
              color: AppColors.successDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _step == 0 ? null : () => setState(() => _step -= 1),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceWhite.withValues(
                    alpha: 0.96,
                  ),
                  foregroundColor: AppColors.darkBlue,
                  disabledBackgroundColor: AppColors.surfaceWhite.withValues(
                    alpha: 0.5,
                  ),
                  disabledForegroundColor: AppColors.textSecondary.withValues(
                    alpha: 0.5,
                  ),
                  side: const BorderSide(color: AppColors.darkBlue, width: 1.5),
                ),
                child: const Text('Previous Step'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ElevatedButton(
                onPressed: isLast ? null : () => setState(() => _step += 1),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                ),
                child: const Text('Next Step'),
              ),
            ),
          ],
        ),
      ],
    );

    // The source scores LEARN here with a Knowledge Check, so completion is
    // recorded by the quiz rather than by a read-confirmation button.
    final check = payload.knowledgeCheck;
    if (check != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          body,
          KnowledgeCheckSection(payload: check, controller: widget.controller),
        ],
      );
    }

    return LearnActivityGate(
      controller: widget.controller,
      title: 'Walkthrough complete',
      message: 'You have finished the guided balancing walkthrough.',
      content: body,
    );
  }
}
