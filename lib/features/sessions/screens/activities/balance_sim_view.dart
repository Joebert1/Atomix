import 'package:flutter/material.dart';

import '../../models/activity_payloads.dart';
import '../../state/session_controller.dart';
import '../../widgets/state_views.dart';
import 'activity_gate.dart';
import 'balance_task_runner.dart';

/// Coefficient-only balancing simulator.
///
/// Drives Session 6 SIMULATE, Session 7 SIMULATE, Session 8 "Live Balancing
/// Lab", Session 9 "Live Coefficient Controller" and Session 10 SIMULATE.
///
/// The equation-by-equation body lives in [BalanceTaskRunner] so that Session
/// 7 PLAY "Make the Atoms Equal" (PDF page 37) can run the identical mechanic
/// without a second copy of the steppers, the atom counters or the pan scale.
/// This view only owns the progress gate and the recorded result.
class BalanceSimView extends StatefulWidget {
  final BalanceSimPayload payload;
  final SessionController controller;

  const BalanceSimView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<BalanceSimView> createState() => _BalanceSimViewState();
}

class _BalanceSimViewState extends State<BalanceSimView> {
  /// Bumping this rebuilds the runner from scratch, which is how "Try again"
  /// returns the student to the first challenge.
  int _run = 0;

  int get _pointsEach => widget.payload.rules?.pointsPerItem ?? 10;

  void _record(int solved) {
    widget.controller.recordResult(
      key: widget.controller.activityKey,
      score: solved * _pointsEach,
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final challenges = widget.payload.challenges;
    if (challenges.isEmpty) {
      return const EmptyStateView(
        title: 'No challenges',
        message: 'There is nothing to balance yet.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: widget.payload.rules,
      completed: (result) => ActivityCompleteView(
        title: 'Balanced!',
        result: result,
        message: 'Balancing complete.',
        messageFor: (r) =>
            'You balanced ${r.score.correct} of ${r.rules.itemCount} '
            'equations for ${r.score.total} points.',
        nextHint: 'Subscripts never changed — only the coefficients did.',
        onRetry: _retry,
        onNext: widget.controller.isLastActivity
            ? null
            : widget.controller.next,
        nextLabel: 'Next Activity',
      ),
      active: BalanceTaskRunner(
        key: ValueKey(_run),
        challenges: challenges,
        pointsPerTask: _pointsEach,
        showProgressCounter: widget.payload.showProgressCounter,
        onFinished: _record,
      ),
    );
  }

  void _retry() {
    widget.controller.clearCurrentActivity();
    setState(() => _run += 1);
  }
}
