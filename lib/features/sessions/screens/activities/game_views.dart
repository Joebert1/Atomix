import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../state/countdown_timer.dart';
import '../../widgets/activity_timer.dart';
import '../../widgets/element_chip.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/score_panel.dart';
import '../../widgets/state_views.dart';
import 'activity_gate.dart';

/// Session 2 PLAY — "Atom Inspector" speed round.
///
/// The student reads a claim such as "H2SO4 has 3 Oxygen atoms" and hits TRUE
/// or FALSE before the bar empties. The truth value is derived by
/// [AtomCountClaim.isTrue] from the Chemistry Engine, never stored.
class ClaimGameView extends StatefulWidget {
  final ClaimGamePayload payload;
  final SessionController controller;

  const ClaimGameView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<ClaimGameView> createState() => _ClaimGameViewState();
}

class _ClaimGameViewState extends State<ClaimGameView> {
  int _index = 0;
  int _correct = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool? _answered;
  bool? _wasCorrect;
  late final CountdownTimer _timer;

  List<AtomCountClaim> get _claims => widget.payload.claims;

  AtomCountClaim get _claim => _claims[_index];

  bool get _isLast => _index == _claims.length - 1;

  @override
  void initState() {
    super.initState();
    _timer = CountdownTimer(totalSeconds: widget.payload.secondsPerClaim);
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_claims.isEmpty) {
      return const EmptyStateView(
        title: 'No claims',
        message: 'This speed round has not been written yet.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: ScoreRules(
        pointsPerItem: 10,
        maxScore: widget.payload.claims.length * 10,
      ),
      completed: (result) => ActivityCompleteView(
        title: 'Inspection complete',
        result: result,
        message: 'Inspection complete.',
        messageFor: (r) =>
            '${r.score.correct} of ${r.rules.itemCount} claims were correct.',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ProgressCounterPill(
                label: 'Claim ${_index + 1} of ${_claims.length}',
              ),
            ),
            if (_streak > 1) ...[
              const SizedBox(width: AppSpacing.sm),
              StatusPill(label: '\u00D7$_streak streak', isPositive: true),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TimeBar(fraction: _timer.fraction),
        const SizedBox(height: AppSpacing.md),
        _ClaimCard(claim: _claim),
        const SizedBox(height: AppSpacing.md),
        if (_answered == null)
          Row(
            children: [
              Expanded(
                child: _Pad(
                  label: 'TRUE',
                  color: AppColors.success,
                  icon: Icons.check_rounded,
                  onTap: () => _answer(true),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Pad(
                  label: 'FALSE',
                  color: AppColors.accentRed,
                  icon: Icons.close_rounded,
                  onTap: () => _answer(false),
                ),
              ),
            ],
          )
        else ...[
          FeedbackBanner(
            kind: _wasCorrect! ? FeedbackKind.correct : FeedbackKind.incorrect,
            message: _wasCorrect! ? 'Correct!' : 'Not quite!',
            explanation: _claim.explanation,
            actionLabel: _isLast ? 'See results' : 'Next claim',
            onAction: _advance,
          ),
          const SizedBox(height: AppSpacing.sm),
          ScoreChipRow(
            score: ScoreBreakdown(
              correct: _correct,
              pointsPerCorrect: 10,
              bonus: _streak * 2,
            ),
          ),
        ],
      ],
    );
  }

  void _answer(bool value) {
    if (_answered != null) return;
    // Ground truth from the Chemistry Engine.
    final correct = value == _claim.isTrue;
    setState(() {
      _answered = true;
      _wasCorrect = correct;
      if (correct) {
        _correct += 1;
        _streak += 1;
        _bestStreak = max(_bestStreak, _streak);
      } else {
        _streak = 0;
      }
    });
    _timer.pause();
  }

  void _advance() {
    if (_isLast) {
      widget.controller.recordResult(
        key: widget.controller.activityKey,
        score: _correct * 10,
      );
      setState(() {});
      return;
    }
    setState(() {
      _index += 1;
      _answered = null;
      _wasCorrect = null;
    });
    _timer.reset();
    _timer.start();
  }

  void _reset() {
    widget.controller.clearCurrentActivity();
    setState(() {
      _index = 0;
      _correct = 0;
      _streak = 0;
      _bestStreak = 0;
      _answered = null;
      _wasCorrect = null;
    });
    _timer.reset();
    _timer.start();
  }
}

class _ClaimCard extends StatelessWidget {
  final AtomCountClaim claim;
  const _ClaimCard({required this.claim});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          ElementChip(symbol: claim.symbol),
          const SizedBox(height: AppSpacing.md),
          Text(
            claim.statement,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pad extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _Pad({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Session 1 PLAY / Session 4 PLAY — a timed matching board.
///
/// Each pair contributes one card on the left and one on the right; a match
/// is only accepted when the two cards belong to the same [MatchPair], so no
/// match can be triggered without actually knowing the answer.
class MatchGameView extends StatefulWidget {
  final MatchGamePayload payload;
  final SessionController controller;

  const MatchGameView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<MatchGameView> createState() => _MatchGameViewState();
}

class _MatchCardData {
  final String text;
  final String pairId;
  final bool isLeft;
  _MatchCardData(this.text, this.pairId, this.isLeft);
}

class _MatchGameViewState extends State<MatchGameView> {
  late List<_MatchCardData> _cards;
  final Set<String> _matched = {};
  int? _firstIndex;
  int _moves = 0;
  int _mistakes = 0;
  bool _wrongThisTime = false;
  CountdownTimer? _timer;
  final Random _random = Random();

  List<MatchPair> get _pairs => widget.payload.pairs;

  @override
  void initState() {
    super.initState();
    _shuffle();
    if (widget.payload.timed) {
      _timer = CountdownTimer(totalSeconds: widget.payload.secondsPerRound);
    }
  }

  void _shuffle() {
    // A boardSize x boardSize grid holds boardSize^2 / 2 pairs; any extra pairs
    // are left out of the round rather than overflowing the board.
    final capacity = widget.payload.boardSize * widget.payload.boardSize ~/ 2;
    final usable = _pairs.take(capacity).toList();

    final left = [
      for (final pair in usable) _MatchCardData(pair.left, pair.right, true),
    ];
    final right = [
      for (final pair in usable) _MatchCardData(pair.right, pair.right, false),
    ];
    _cards = [...left, ...right]..shuffle(_random);
  }

  @override
  void dispose() {
    _timer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_pairs.isEmpty) {
      return const EmptyStateView(
        title: 'No pairs',
        message: 'This matching game has not been written yet.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: ScoreRules(pointsPerItem: 10, maxScore: (_cards.length ~/ 2) * 10),
      // This board scores every cleared pair plus a speed bonus, so the
      // recorded score is not a plain multiple of the per-item award and the
      // breakdown has to be stated rather than reversed from the total.
      breakdown: () {
        final pairs = _cards.length ~/ 2;
        final recorded = widget.controller.scoreFor(
          widget.controller.activityKey,
        );
        return ScoreBreakdown(
          correct: pairs,
          pointsPerCorrect: 10,
          bonus: recorded - pairs * 10,
        );
      }(),
      completed: (result) => ActivityCompleteView(
        title: 'Board cleared',
        result: result,
        message: 'Board cleared.',
        messageFor: (r) =>
            'You matched ${r.rules.itemCount} pairs for ${r.score.total} '
            'points.',
        nextHint: 'Faster matches earn a higher streak multiplier.',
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
    final boardPairs = _cards.length ~/ 2;
    final cleared = _matched.length == boardPairs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ProgressCounterPill(
                label: 'Matched ${_matched.length} of ${_cards.length ~/ 2}',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(
              label:
                  '$_moves moves'
                  ' wrong',
              isPositive: _mistakes == 0,
              showIcon: false,
            ),
          ],
        ),
        if (_timer != null) ...[
          const SizedBox(height: 6),
          TimeBar(fraction: _timer!.fraction),
        ],
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < 340 ? 2 : 3;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1.6,
              ),
              itemCount: _cards.length,
              itemBuilder: (context, i) {
                final card = _cards[i];
                if (_matched.contains(card.pairId)) {
                  return _MatchedTile(text: card.text);
                }
                final selected = _firstIndex == i;
                return _GameCard(
                  text: card.text,
                  isSelected: selected,
                  isWrong: _wrongThisTime && selected,
                  onTap: () => _tap(i),
                );
              },
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        if (cleared)
          FeedbackBanner(
            kind: FeedbackKind.correct,
            message: 'Board cleared!',
            explanation:
                'All ${_cards.length ~/ 2} pairs matched in $_moves moves. '
                'Try to beat your time.',
            actionLabel: 'See results',
            onAction: () {
              widget.controller.recordResult(
                key: widget.controller.activityKey,
                score: _scoreFor(_moves),
              );
              // Rebuild so ActivityGate swaps in the completion view.
              setState(() {});
            },
          )
        else
          DisabledHint(
            message: _firstIndex == null
                ? 'Tap the first card, then its match.'
                : 'Now tap the card that goes with it.',
          ),
      ],
    );
  }

  int _scoreFor(int moves) {
    // Fewer moves scores higher; a clear board is always worth something.
    final bonus = (moves * 2).clamp(0, 20);
    return (_cards.length ~/ 2) * 10 + bonus;
  }

  void _tap(int index) {
    final card = _cards[index];
    if (_matched.contains(card.pairId)) return;

    if (_firstIndex == null) {
      setState(() {
        _firstIndex = index;
        _wrongThisTime = false;
      });
      return;
    }

    if (_firstIndex == index) {
      setState(() => _firstIndex = null);
      return;
    }

    final first = _cards[_firstIndex!];
    _moves += 1;

    if (first.pairId == card.pairId && (first.isLeft != card.isLeft)) {
      setState(() {
        _matched.add(card.pairId);
        _firstIndex = null;
        _wrongThisTime = false;
      });
      if (_matched.length == _pairs.length) {
        _timer?.pause();
      }
    } else {
      // A wrong pair is never accepted: the cards simply stay on the board and
      // the mistake is reported in the status line below.
      setState(() {
        _wrongThisTime = true;
        _firstIndex = null;
        _mistakes += 1;
      });
    }
  }

  void _reset() {
    widget.controller.clearCurrentActivity();
    setState(() {
      _shuffle();
      _matched.clear();
      _firstIndex = null;
      _moves = 0;
      _wrongThisTime = false;
    });
    _timer?.reset();
    _timer?.start();
  }
}

class _GameCard extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isWrong;
  final VoidCallback onTap;

  const _GameCard({
    required this.text,
    required this.isSelected,
    required this.isWrong,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isWrong
        ? AppColors.accentRed
        : isSelected
        ? AppColors.darkBlue
        : AppColors.primaryBlue.withValues(alpha: 0.35);

    final textColor = isWrong
        ? const Color(0xFFC62828)
        : isSelected
        ? AppColors.darkBlue
        : AppColors.textPrimary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: text,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isSelected || isWrong
                ? Color.alphaBlend(color.withValues(alpha: 0.14), Colors.white)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchedTile extends StatelessWidget {
  final String text;
  const _MatchedTile({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          AppColors.success.withValues(alpha: 0.14),
          Colors.white,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success, width: 2),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.successDark,
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}
