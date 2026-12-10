import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../state/countdown_timer.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/activity_results_panel.dart';
import '../../widgets/activity_timer.dart';
import '../../widgets/difficulty_selector.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/score_panel.dart';
import '../../widgets/stage_rail.dart';
import '../../widgets/state_views.dart';
import 'balance_task_runner.dart';

/// Multiple-choice quiz renderer.
///
/// Drives Session 3 PLAY, Session 4 PLAY, Session 5 PLAY, Session 6 PLAY,
/// Session 7 PLAY, Session 8 PLAY, Session 9 PLAY and Session 10
/// LEARN/EXPLORE/PLAY.
///
/// Grading always uses [SessionQuestion.correctIndex], and every key in the
/// catalog is validated when the session content is built.
class QuizView extends StatefulWidget {
  final QuizPayload payload;
  final SessionController controller;
  final int stageCount;

  const QuizView({
    super.key,
    required this.payload,
    required this.controller,
    this.stageCount = 5,
  });

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _index = 0;
  int _correct = 0;
  int? _selected;
  bool _submitted = false;
  final Set<String> _missed = {};
  final Set<String> _recordedMissed = {};
  bool _isReviewingMistakes = false;
  CountdownTimer? _timer;
  String? _selectedDifficulty;
  List<SessionQuestion>? _activeQuestions;

  /// Session 7 PLAY (PDF page 37) opens with five printed balance-it tasks
  /// before the multiple-choice bank.
  bool _balanceDone = false;

  List<SessionQuestion> get _questions {
    if (_activeQuestions != null) return _activeQuestions!;
    if (_selectedDifficulty != null) {
      final filtered = widget.payload.questions
          .where((q) => q.difficulty == _selectedDifficulty)
          .toList();
      if (filtered.isNotEmpty) return filtered;
    }
    return widget.payload.questions;
  }

  List<BalanceChallenge> get _balanceTasks => widget.payload.balanceTasks;

  bool get _needsBalancePhase => _balanceTasks.isNotEmpty && !_balanceDone;

  SessionQuestion get _question => _questions[_index];

  bool get _isLast => _index == _questions.length - 1;

  ScoreRules get _rules => widget.payload.rules;

  @override
  void initState() {
    super.initState();
    if (widget.payload.difficultyOptions != null &&
        widget.payload.difficultyOptions!.isNotEmpty) {
      _selectedDifficulty =
          widget.payload.initialDifficulty ??
          widget.payload.difficultyOptions!.first.id;
    }
    final seconds = widget.payload.secondsPerQuestion;
    if (seconds != null) {
      _timer = CountdownTimer(totalSeconds: seconds);
    }
  }

  @override
  void dispose() {
    _timer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const EmptyStateView(
        title: 'No questions',
        message: 'This quiz has not been written yet.',
      );
    }

    if (!_isReviewingMistakes &&
        widget.controller.isActivityComplete(widget.controller.activityKey)) {
      return _buildResults(_buildResult());
    }
    if (_needsBalancePhase) return _buildBalancePhase();
    return _buildActive();
  }

  // --- balance phase (Session 7 PLAY, PDF page 37) -----------------------

  /// "Make the Atoms Equal": the five printed sample questions, answered with
  /// the same coefficient-entry mechanic the source describes ("choose or
  /// enter the correct coefficients to balance it").
  ///
  /// These tasks are required but carry no points: page 37 prints a point
  /// value for the ten multiple-choice items only, so the score reported at
  /// the end remains exactly `correct x 5`, max 50.
  Widget _buildBalancePhase() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CardStrip(
          title: 'Make the Atoms Equal',
          caption:
              'Balance each equation, then answer the ten questions that '
              'follow.',
          icon: Icons.balance_rounded,
          color: AppColors.primaryBlue,
        ),
        const SizedBox(height: AppSpacing.md),
        BalanceTaskRunner(
          challenges: _balanceTasks,
          pointsPerTask: 0,
          showScore: false,
          taskNoun: 'Equation',
          nextLabel: 'Next Equation',
          finishLabel: 'Start Questions',
          onFinished: (_) => setState(() => _balanceDone = true),
        ),
      ],
    );
  }

  // --- active ------------------------------------------------------------

  Widget _buildActive() {
    return switch (widget.payload.variant) {
      QuizVariant.standard => _buildStandard(),
      QuizVariant.powerUpCards => _buildPowerUp(),
      QuizVariant.caseCards => _buildCases(),
      QuizVariant.arenaRounds => _buildArena(),
    };
  }

  /// The shared question + options + feedback body.
  Widget _buildQuestionBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_timer != null) ...[
          TimeBar(fraction: _timer!.fraction),
          const SizedBox(height: AppSpacing.sm),
        ],
        _QuestionCard(
          question: _question,
          eyebrow: _eyebrowFor(widget.payload.variant),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < _question.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _ChoiceCard(
              letter: SessionQuestion.letterFor(i),
              text: _question.choices[i],
              state: _stateFor(i),
              onTap: _submitted ? null : () => _select(i),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (_submitted)
          FeedbackBanner(
            kind: _selected == _question.correctIndex
                ? FeedbackKind.correct
                : FeedbackKind.incorrect,
            message: _selected == _question.correctIndex
                ? 'Correct!'
                : 'Not quite!',
            explanation: _feedbackText(),
            actionLabel: _isLast ? 'See results' : 'Next Question',
            onAction: _advance,
          )
        else
          PillButtonRow(
            actions: [
              PillAction(
                label: 'Submit Answer',
                icon: Icons.send_rounded,
                onPressed: _selected == null ? null : _submit,
              ),
            ],
          ),
      ],
    );
  }

  void _onDifficultySelected(String id) {
    if (_selectedDifficulty == id) return;
    setState(() {
      _selectedDifficulty = id;
      _isReviewingMistakes = false;
      _activeQuestions = null;
      _index = 0;
      _correct = 0;
      _selected = null;
      _submitted = false;
      _missed.clear();
      _recordedMissed.clear();
    });
    _timer?.reset();
    _timer?.start();
  }

  Widget _buildStandard() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.payload.difficultyOptions != null &&
          widget.payload.difficultyOptions!.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: DifficultySelector(
            compact: true,
            selectedId: _selectedDifficulty,
            options: widget.payload.difficultyOptions!,
            onSelected: _onDifficultySelected,
          ),
        ),
      ],
      StageRail(currentStage: _stageForIndex, stages: _stages),
      const SizedBox(height: AppSpacing.md),
      _ProgressHeader(
        index: _index,
        total: _questions.length,
        correct: _correct,
        pointsEach: _rules.pointsPerItem,
        score: _correct * _rules.pointsPerItem,
      ),
      const SizedBox(height: AppSpacing.md),
      _buildQuestionBody(),
    ],
  );

  /// Session 10 LEARN — Chemistry Power-Up review cards.
  Widget _buildPowerUp() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _CardStrip(
        title: 'Chemistry Power-Up',
        caption:
            'Review the essential concepts from Sessions 1 to 9. '
            'Card ${_index + 1} of ${_questions.length}.',
        icon: Icons.bolt_rounded,
        color: AppColors.primaryBlue,
      ),
      const SizedBox(height: AppSpacing.md),
      _buildQuestionBody(),
    ],
  );

  /// Session 10 EXPLORE — numbered detective cases.
  Widget _buildCases() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _ProgressHeader(
        index: _index,
        total: _questions.length,
        correct: _correct,
        pointsEach: _rules.pointsPerItem,
        score: _correct * _rules.pointsPerItem,
      ),
      const SizedBox(height: AppSpacing.sm),
      Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.primaryBlue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryBlue.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.folder_shared_rounded,
              size: 18,
              color: AppColors.primaryBlue,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Case ${_index + 1} \u2014 find the imbalance',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _buildQuestionBody(),
    ],
  );

  /// Session 10 PLAY — the three-round Atom Guardian arena.
  Widget _buildArena() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _ArenaHeader(
        roundTitles: widget.payload.roundTitles,
        questionIndex: _index,
        total: _questions.length,
        score: _correct * _rules.pointsPerItem,
        maxScore: _rules.maxScore,
      ),
      const SizedBox(height: AppSpacing.md),
      _buildQuestionBody(),
    ],
  );

  String _eyebrowFor(QuizVariant variant) {
    if (_isReviewingMistakes) {
      return 'Reviewing Mistake ${_index + 1} of ${_questions.length}';
    }
    return switch (variant) {
      QuizVariant.standard => 'Question ${_index + 1}',
      QuizVariant.powerUpCards => 'Power-Up Card ${_index + 1}',
      QuizVariant.caseCards => 'Case ${_index + 1}',
      QuizVariant.arenaRounds => _roundTitle,
    };
  }

  String get _roundTitle {
    final titles = widget.payload.roundTitles;
    if (titles.isEmpty) return 'Question ${_index + 1}';
    final perRound = (_questions.length / titles.length).round();
    final round = (_index ~/ perRound).clamp(0, titles.length - 1);
    return titles[round];
  }

  String _feedbackText() {
    if (_selected == _question.correctIndex) {
      return _question.correctFeedback ?? _question.explanation;
    }
    return _question.incorrectFeedback ??
        '${_question.explanation}\n\nThe correct answer is '
            '${SessionQuestion.letterFor(_question.correctIndex)}. '
            '${_question.correctChoice}';
  }

  _ChoiceState _stateFor(int i) {
    if (!_submitted) {
      return _selected == i ? _ChoiceState.selected : _ChoiceState.idle;
    }
    if (i == _question.correctIndex) return _ChoiceState.correct;
    if (i == _selected) return _ChoiceState.wrong;
    return _ChoiceState.idle;
  }

  void _select(int i) => setState(() => _selected = i);

  void _submit() {
    final correct = _selected == _question.correctIndex;
    setState(() {
      _submitted = true;
      if (correct) {
        _correct += 1;
      } else {
        _missed.add(_question.id);
        if (!_isReviewingMistakes) {
          _recordedMissed.add(_question.id);
        }
      }
    });
    _timer?.pause();
  }

  void _advance() {
    if (_isLast) {
      if (_isReviewingMistakes) {
        setState(() {
          _isReviewingMistakes = false;
          _activeQuestions = null;
          _index = 0;
          _selected = null;
          _submitted = false;
        });
        return;
      }
      widget.controller.recordResult(
        key: widget.controller.activityKey,
        score: _correct * _rules.pointsPerItem,
      );
      setState(() {});
      return;
    }
    setState(() {
      _index += 1;
      _selected = null;
      _submitted = false;
    });
    _timer?.reset();
    _timer?.start();
  }

  // --- results -----------------------------------------------------------

  List<SessionStage> get _stages => List.generate(
    widget.stageCount,
    (i) => SessionStage(number: i + 1, title: 'Stage ${i + 1}', blurb: ''),
  );

  int get _stageForIndex {
    final raw = ((_index + 1) / _questions.length * widget.stageCount).ceil();
    return raw.clamp(1, widget.stageCount);
  }

  ActivityResult _buildResult() {
    // A result that has already been recorded must be read back from the
    // controller. This view's own counters are widget state: leaving the
    // activity and coming back disposes this State and rebuilds it from zero,
    // so re-deriving the score from `_correct` would report a finished quiz as
    // a blank one. The source requires the results screen to show the real
    // final score (PDF page 54, Session 9: 45-50 = "Complex Equation Expert").
    final recorded = widget.controller.scoreFor(widget.controller.activityKey);
    final perItem = _rules.pointsPerItem <= 0 ? 1 : _rules.pointsPerItem;
    final total =
        widget.controller.isActivityComplete(widget.controller.activityKey)
        ? recorded
        : _correct * _rules.pointsPerItem;
    final correct = total ~/ perItem;

    final totalQuestions = _questions.length;
    final displayMissed = _recordedMissed.isNotEmpty
        ? _recordedMissed
        : _missed;

    return ActivityResult(
      score: ScoreBreakdown(
        correct: correct,
        incorrect: (totalQuestions - correct).clamp(0, totalQuestions),
        pointsPerCorrect: perItem,
      ),
      rules: _rules,
      reviewTopics: displayMissed.map(_topicFor).toList(),
      missedQuestionIds: displayMissed.toList(),
      badgeId: _rules.bandFor(total).badge,
    );
  }

  Widget _buildResults(ActivityResult result) {
    final sessionNum = widget.controller.session.number;
    final isLast = widget.controller.isLastActivity;

    final String retryLabel;
    final String finishLabel;

    if (sessionNum == 9) {
      retryLabel = 'Practice Again';
      finishLabel = 'Return to Sessions';
    } else if (sessionNum == 10) {
      retryLabel = 'Replay Challenge';
      finishLabel = 'Finish Session';
    } else if (sessionNum == 8) {
      retryLabel = 'Play Again';
      finishLabel = 'Return to Sessions';
    } else {
      retryLabel = 'Play Again';
      finishLabel = isLast ? 'Finish Session' : 'Next Activity';
    }

    final hasMistakes = _recordedMissed.isNotEmpty || _missed.isNotEmpty;

    return ActivityResultsPanel(
      result: result,
      retryLabel: retryLabel,
      finishLabel: finishLabel,
      onReviewMistakes: hasMistakes ? _reviewMistakes : null,
      onRetry: _restart,
      onReviewLesson: () => widget.controller.goToActivity(0),
      onFinish: isLast
          ? () => Navigator.of(context).maybePop()
          : () => widget.controller.next(),
    );
  }

  String _topicFor(String questionId) {
    for (final question in _questions) {
      if (question.id == questionId) {
        final head = question.prompt.split('?').first.trim();
        return head.length <= 42 ? head : '${head.substring(0, 40)}\u2026';
      }
    }
    return questionId;
  }

  void _reviewMistakes() {
    final missedIds = _recordedMissed.isNotEmpty
        ? Set<String>.from(_recordedMissed)
        : Set<String>.from(_missed);
    final missedQuestions = widget.payload.questions
        .where((q) => missedIds.contains(q.id))
        .toList();
    if (missedQuestions.isEmpty) return;

    // Do NOT call clearCurrentActivity(): the student's original score
    // and session progress must be preserved during remediation.
    setState(() {
      _isReviewingMistakes = true;
      _activeQuestions = missedQuestions;
      _index = 0;
      _correct = 0;
      _selected = null;
      _submitted = false;
      _missed.clear();
    });
    _timer?.reset();
    _timer?.start();
  }

  void _restart() {
    widget.controller.clearCurrentActivity();
    setState(() {
      _isReviewingMistakes = false;
      _activeQuestions = null;
      _index = 0;
      _correct = 0;
      _selected = null;
      _submitted = false;
      _missed.clear();
      _recordedMissed.clear();
    });
    _timer?.reset();
    _timer?.start();
  }
}

enum _ChoiceState { idle, selected, correct, wrong }

class _ChoiceCard extends StatelessWidget {
  final String letter;
  final String text;
  final _ChoiceState state;
  final VoidCallback? onTap;

  const _ChoiceCard({
    required this.letter,
    required this.text,
    required this.state,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (Color border, Color fill, Color accent) = switch (state) {
      _ChoiceState.idle => (
        AppColors.divider,
        AppColors.surfaceWhite.withValues(alpha: 0.96),
        const Color(0xFF546E7A),
      ),
      _ChoiceState.selected => (
        AppColors.darkBlue,
        Color.alphaBlend(
          AppColors.primaryBlue.withValues(alpha: 0.12),
          Colors.white,
        ),
        AppColors.darkBlue,
      ),
      _ChoiceState.correct => (
        AppColors.successDark,
        Color.alphaBlend(
          AppColors.success.withValues(alpha: 0.14),
          Colors.white,
        ),
        AppColors.successDark,
      ),
      _ChoiceState.wrong => (
        AppColors.errorDark,
        Color.alphaBlend(
          AppColors.accentRed.withValues(alpha: 0.12),
          Colors.white,
        ),
        AppColors.errorDark,
      ),
    };

    return Semantics(
      button: onTap != null,
      selected: state == _ChoiceState.selected,
      label: 'Option $letter: $text',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.body.copyWith(
                    fontWeight: state == _ChoiceState.idle
                        ? FontWeight.w400
                        : FontWeight.w700,
                  ),
                ),
              ),
              if (state == _ChoiceState.correct)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                ),
              if (state == _ChoiceState.wrong)
                const Icon(Icons.cancel_rounded, color: AppColors.accentRed),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final SessionQuestion question;
  final String eyebrow;

  const _QuestionCard({required this.question, required this.eyebrow});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              color: AppColors.darkBlue,
            ),
          ),
          const SizedBox(height: 6),
          Text(_withSubscripts(question.prompt), style: AppTypography.body),
        ],
      ),
    );
  }
}

/// Question text is authored with real subscripts already; this keeps any
/// stray plain-digit formula readable too.
String _withSubscripts(String text) => text.replaceAllMapped(
  RegExp(r'([A-Z][a-z]?)(\d+)'),
  (m) => prettyFormula(m.group(0)!),
);

/// Session 10 LEARN header strip.
class _CardStrip extends StatelessWidget {
  final String title;
  final String caption;
  final IconData icon;
  final Color color;

  const _CardStrip({
    required this.title,
    required this.caption,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color == AppColors.primaryBlue
        ? AppColors.darkBlue
        : color;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 30),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 13,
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

/// Session 10 PLAY header: the Atom Guardian arena with three mission gates.
class _ArenaHeader extends StatelessWidget {
  final List<String> roundTitles;
  final int questionIndex;
  final int total;
  final int score;
  final int maxScore;

  const _ArenaHeader({
    required this.roundTitles,
    required this.questionIndex,
    required this.total,
    required this.score,
    required this.maxScore,
  });

  @override
  Widget build(BuildContext context) {
    final perRound = roundTitles.isEmpty
        ? total
        : (total / roundTitles.length).round().clamp(1, total);
    final round = roundTitles.isEmpty
        ? 0
        : (questionIndex ~/ perRound).clamp(0, roundTitles.length - 1);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.darkBlue,
            AppColors.accentRed.withValues(alpha: 0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_rounded, color: Colors.white, size: 28),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Atomix Final Arena',
                      style: AppTypography.cardTitle.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$score / $maxScore points',
                      style: AppTypography.caption.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (roundTitles.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (var i = 0; i < roundTitles.length; i++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: i == round
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Center(
                        child: Text(
                          'Gate ${i + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: i == round
                                ? AppColors.darkBlue
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              roundTitles[round],
              style: AppTypography.caption.copyWith(color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final int index;
  final int total;
  final int correct;
  final int pointsEach;
  final int score;

  const _ProgressHeader({
    required this.index,
    required this.total,
    required this.correct,
    required this.pointsEach,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Question ${index + 1} of $total',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
            StatusPill(label: '$score pts', isPositive: true, showIcon: false),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: total == 0 ? 0 : (index + 1) / total,
          minHeight: 6,
          backgroundColor: Colors.white.withValues(alpha: 0.35),
          valueColor: const AlwaysStoppedAnimation(Colors.white),
        ),
      ],
    );
  }
}
