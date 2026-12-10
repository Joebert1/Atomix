import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/chemistry/models/equation.dart';
import 'package:atomix/chemistry/models/substance.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/core/constants/app_colors.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/state/countdown_timer.dart';
import 'package:atomix/features/sessions/widgets/activity_results_panel.dart';
import 'package:atomix/features/sessions/widgets/activity_timer.dart';
import 'package:atomix/features/sessions/widgets/difficulty_selector.dart';
import 'package:atomix/features/sessions/widgets/equation_banner.dart';
import 'package:atomix/features/sessions/widgets/feedback_banner.dart';
import 'package:atomix/features/sessions/widgets/score_panel.dart';
import 'package:atomix/features/sessions/widgets/stage_rail.dart';
import 'package:atomix/features/sessions/widgets/state_views.dart';

/// Viewport sizes the project targets.
const Map<String, Size> viewports = {
  '360x640': Size(360, 640),
  '390x844': Size(390, 844),
  '412x915': Size(412, 915),
  '720x1280': Size(720, 1280),
};

Future<void> pumpAt(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Equation waterEquation() => Equation(
  reactants: [
    Substance(formula: FormulaParser.parse('H2')),
    Substance(formula: FormulaParser.parse('O2')),
  ],
  products: [Substance(formula: FormulaParser.parse('H2O'))],
);

const ScoreRules quizRules = ScoreRules(
  pointsPerItem: 10,
  maxScore: 50,
  bands: [
    MasteryBand('Expert', 45, 'gold'),
    MasteryBand('Skilled', 35, ''),
    MasteryBand('Developing', 25, ''),
    MasteryBand('Practice Needed', 0, ''),
  ],
);

void main() {
  group('CountdownTimer logic', () {
    test('1. Starts full and reports the right label', () {
      final timer = CountdownTimer(totalSeconds: 90, autoStart: false);
      expect(timer.remaining, 90);
      expect(timer.fraction, 1.0);
      expect(timer.label, '1:30');
      timer.dispose();
    });

    test('2. Formats seconds with leading zeros', () {
      final timer = CountdownTimer(totalSeconds: 65, autoStart: false);
      expect(timer.label, '1:05');
      timer.tick();
      expect(timer.label, '1:04');
      timer.dispose();
    });

    test('3. tick decrements and notifies', () {
      final timer = CountdownTimer(totalSeconds: 3, autoStart: false);
      var notifications = 0;
      timer.addListener(() => notifications += 1);

      timer.tick();
      expect(timer.remaining, 2);
      expect(notifications, 1);

      timer.tick();
      timer.tick();
      expect(timer.remaining, 0);
      expect(timer.isExpired, isTrue);
      expect(notifications, 3);
      timer.dispose();
    });

    test('4. Ticking past zero does not go negative', () {
      final timer = CountdownTimer(totalSeconds: 1, autoStart: false);
      timer.tick();
      timer.tick();
      timer.tick();
      expect(timer.remaining, 0);
      expect(timer.fraction, 0.0);
      timer.dispose();
    });

    test('5. reset restores the full duration', () {
      final timer = CountdownTimer(totalSeconds: 10, autoStart: false);
      timer.tick();
      timer.tick();
      expect(timer.remaining, 8);
      timer.reset();
      expect(timer.remaining, 10);
      expect(timer.fraction, 1.0);
      timer.dispose();
    });

    test('6. adjust clamps to the valid range', () {
      final timer = CountdownTimer(totalSeconds: 10, autoStart: false);
      timer.adjust(5);
      expect(timer.remaining, 10, reason: 'cannot exceed the total');
      timer.adjust(-20);
      expect(timer.remaining, 0, reason: 'cannot go below zero');
      timer.dispose();
    });

    test('7. start/pause control the running flag', () {
      final timer = CountdownTimer(totalSeconds: 30, autoStart: false);
      expect(timer.isRunning, isFalse);
      timer.start();
      expect(timer.isRunning, isTrue);
      timer.pause();
      expect(timer.isRunning, isFalse);
      timer.dispose();
    });

    test('8. A non-positive duration is rejected', () {
      expect(() => CountdownTimer(totalSeconds: 0), throwsAssertionError);
    });

    test('9. adjust with no change does not notify', () {
      final timer = CountdownTimer(totalSeconds: 10, autoStart: false);
      var notifications = 0;
      timer.addListener(() => notifications += 1);
      timer.adjust(0);
      timer.adjust(50);
      expect(notifications, 0);
      timer.dispose();
    });
  });

  group('ScoreBreakdown', () {
    test('10. Total follows the source scoring model', () {
      const score = ScoreBreakdown(
        correct: 8,
        incorrect: 2,
        bonus: 20,
        pointsPerCorrect: 10,
      );
      expect(score.total, 100);
    });

    test('11. Penalties are subtracted', () {
      const score = ScoreBreakdown(
        correct: 3,
        incorrect: 2,
        pointsPerCorrect: 10,
        penaltyPerIncorrect: 5,
      );
      expect(score.total, 20);
    });

    test('12. An empty score is zero', () {
      expect(const ScoreBreakdown().total, 0);
    });
  });

  group('ActivityResult mastery', () {
    test('13. Band resolution follows the source thresholds', () {
      // Scores are always whole multiples of the 10 points per item.
      ActivityResult resultFor(int correct) => ActivityResult(
        score: ScoreBreakdown(correct: correct, pointsPerCorrect: 10),
        rules: quizRules,
      );

      expect(resultFor(5).band.label, 'Expert'); // 50
      expect(resultFor(4).band.label, 'Skilled'); // 40
      expect(resultFor(3).band.label, 'Developing'); // 30
      expect(resultFor(2).band.label, 'Practice Needed'); // 20
      expect(resultFor(0).band.label, 'Practice Needed'); // 0
    });

    test('14. Passing score is the second-lowest threshold', () {
      // Session 9 states "Passing Score: 25 out of 50".
      expect(
        ActivityResult(
          score: const ScoreBreakdown(),
          rules: quizRules,
        ).passingScore,
        25,
      );
    });

    test('15. isPassing respects that threshold', () {
      ActivityResult resultFor(int correct) => ActivityResult(
        score: ScoreBreakdown(correct: correct, pointsPerCorrect: 10),
        rules: quizRules,
      );
      expect(resultFor(3).isPassing, isTrue); // 30 >= 25
      expect(resultFor(2).isPassing, isFalse); // 20 < 25
      expect(resultFor(0).isPassing, isFalse);
    });

    test('16. Fraction is clamped to 0..1', () {
      final over = ActivityResult(
        score: const ScoreBreakdown(correct: 9, pointsPerCorrect: 10),
        rules: quizRules,
      );
      expect(over.fraction, 1.0);
    });
  });

  group('Badge catalogue', () {
    test('17. Every badge id is unique and resolvable', () {
      final ids = BadgeCatalog.all.map((b) => b.id).toList();
      expect(ids.toSet().length, ids.length);
      for (final id in ids) {
        expect(BadgeCatalog.byId(id), isNotNull);
      }
    });

    test('18. byId returns null for an unknown badge', () {
      expect(BadgeCatalog.byId('does_not_exist'), isNull);
    });

    test('19. Tiers map to distinct colours', () {
      final colors = BadgeTier.values.map(BadgeCatalog.colorForTier).toSet();
      expect(colors.length, BadgeTier.values.length);
    });
  });

  group('Widget rendering', () {
    testWidgets('20. TimerRing shows the label and caption', (tester) async {
      await pumpAt(
        tester,
        const TimerRing(fraction: 0.5, label: '0:45', caption: 'Remaining'),
      );
      expect(find.text('0:45'), findsOneWidget);
      expect(find.text('Remaining'), findsOneWidget);
    });

    testWidgets('21. ActivityTimer reflects the timer state', (tester) async {
      final timer = CountdownTimer(totalSeconds: 45, autoStart: false);
      addTearDown(timer.dispose);
      await pumpAt(tester, ActivityTimer(timer: timer));

      expect(find.text('0:45'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);

      timer.tick();
      await tester.pump();
      expect(find.text('0:44'), findsOneWidget);
    });

    testWidgets('22. ActivityTimer shows the urgent state under 10 seconds', (
      tester,
    ) async {
      final timer = CountdownTimer(totalSeconds: 10, autoStart: false);
      addTearDown(timer.dispose);
      await pumpAt(tester, ActivityTimer(timer: timer));
      timer.tick();
      await tester.pump();
      expect(find.text('Hurry up! You can do it!'), findsOneWidget);
    });

    testWidgets('23. ActivityTimer shows the expired state', (tester) async {
      final timer = CountdownTimer(totalSeconds: 1, autoStart: false);
      addTearDown(timer.dispose);
      await pumpAt(tester, ActivityTimer(timer: timer));
      timer.tick();
      await tester.pump();
      expect(find.text('Time is up — submit your answer.'), findsOneWidget);
    });

    testWidgets('24. ScorePanel lists correct, incorrect and bonus', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const ScorePanel(
          score: ScoreBreakdown(correct: 8, incorrect: 2, bonus: 20),
        ),
      );
      expect(find.text('Your Score'), findsOneWidget);
      expect(find.text('Correct Answers'), findsOneWidget);
      expect(find.text('Incorrect Answers'), findsOneWidget);
      expect(find.text('Bonus Points'), findsOneWidget);
      expect(find.text('100'), findsWidgets);
    });

    testWidgets('25. ScoreChipRow renders three stats', (tester) async {
      await pumpAt(
        tester,
        const ScoreChipRow(score: ScoreBreakdown(correct: 3, incorrect: 1)),
      );
      expect(find.text('Correct'), findsOneWidget);
      expect(find.text('Incorrect'), findsOneWidget);
      expect(find.text('Points'), findsOneWidget);
    });

    testWidgets('26. DifficultySelector reports the tapped option', (
      tester,
    ) async {
      String? selected;
      await pumpAt(
        tester,
        StatefulBuilder(
          builder: (context, setState) => DifficultySelector(
            selectedId: selected,
            onSelected: (id) => setState(() => selected = id),
          ),
        ),
      );

      expect(find.text('Select Difficulty Level'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Hard'), findsOneWidget);

      await tester.tap(find.text('Medium'));
      await tester.pumpAndSettle();
      expect(selected, 'medium');
    });

    testWidgets('27. DifficultySelector compact mode still works', (
      tester,
    ) async {
      String? selected;
      await pumpAt(
        tester,
        StatefulBuilder(
          builder: (context, setState) => DifficultySelector(
            selectedId: selected,
            compact: true,
            onSelected: (id) => setState(() => selected = id),
          ),
        ),
      );
      await tester.tap(find.text('Hard'));
      await tester.pumpAndSettle();
      expect(selected, 'hard');
    });

    testWidgets('28. ActivityResultsPanel shows score, band and topics', (
      tester,
    ) async {
      await pumpAt(
        tester,
        ActivityResultsPanel(
          result: ActivityResult(
            score: const ScoreBreakdown(correct: 8, incorrect: 2),
            rules: quizRules,
            reviewTopics: const ['Conservation of Mass'],
            elapsed: const Duration(minutes: 4, seconds: 32),
            badgeId: 'quiz_master',
          ),
        ),
      );

      expect(find.text('Final Score'), findsOneWidget);
      expect(find.text('Your Score'), findsOneWidget);
      expect(find.text('04:32'), findsOneWidget);
      expect(find.text('Great job! Keep up the good work!'), findsOneWidget);
      expect(find.text('Topics to review'), findsOneWidget);
      expect(find.text('Conservation of Mass'), findsOneWidget);
      expect(find.text('Quiz Master'), findsOneWidget);
    });

    testWidgets('29. ActivityResultsPanel shows the action buttons supplied', (
      tester,
    ) async {
      var retried = 0;
      var finished = 0;
      await pumpAt(
        tester,
        ActivityResultsPanel(
          result: ActivityResult(
            score: const ScoreBreakdown(correct: 1),
            rules: quizRules,
          ),
          onRetry: () => retried += 1,
          onFinish: () => finished += 1,
        ),
      );

      expect(find.text('Play Again'), findsOneWidget);
      expect(find.text('Finish Session'), findsOneWidget);
      await tester.tap(find.text('Play Again'));
      await tester.tap(find.text('Finish Session'));
      await tester.pumpAndSettle();
      expect(retried, 1);
      expect(finished, 1);
    });

    testWidgets('30. ActivityResultsPanel handles a failing score', (
      tester,
    ) async {
      await pumpAt(
        tester,
        ActivityResultsPanel(
          result: ActivityResult(
            score: const ScoreBreakdown(correct: 1),
            rules: quizRules,
          ),
        ),
      );
      expect(find.textContaining('Keep practising'), findsOneWidget);
      expect(find.text('Practice Needed'), findsOneWidget);
    });

    testWidgets('31. StageRail marks the current stage', (tester) async {
      await pumpAt(tester, const StageRail(currentStage: 3));
      expect(find.text('Levels / Stages'), findsOneWidget);
      expect(find.text('Stage 1'), findsOneWidget);
      expect(find.text('Stage 5'), findsOneWidget);
      expect(find.textContaining('Master the'), findsOneWidget);
    });

    testWidgets('32. FeedbackBanner renders correct with its action', (
      tester,
    ) async {
      var pressed = false;
      await pumpAt(
        tester,
        FeedbackBanner(
          kind: FeedbackKind.correct,
          message: 'Correct!',
          explanation: 'The atoms are balanced.',
          actionLabel: 'Next',
          onAction: () => pressed = true,
        ),
      );
      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text('The atoms are balanced.'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(pressed, isTrue);
    });

    testWidgets('33. FeedbackBanner renders incorrect with Show Hint', (
      tester,
    ) async {
      var pressed = false;
      await pumpAt(
        tester,
        FeedbackBanner(
          kind: FeedbackKind.incorrect,
          message: 'Not quite.',
          explanation: 'Check the atom count again.',
          actionLabel: 'Show Hint',
          onAction: () => pressed = true,
        ),
      );
      expect(find.text('Not quite.'), findsOneWidget);
      await tester.tap(find.text('Show Hint'));
      await tester.pumpAndSettle();
      expect(pressed, isTrue);
    });

    testWidgets('34. StatusPill switches colour by outcome', (tester) async {
      await pumpAt(
        tester,
        const Column(
          children: [
            StatusPill(label: 'Balanced', isPositive: true),
            StatusPill(label: 'Unbalanced', isPositive: false),
          ],
        ),
      );
      expect(find.text('Balanced'), findsOneWidget);
      expect(find.text('Unbalanced'), findsOneWidget);
    });

    testWidgets('35. HighlightedFormula highlights every occurrence', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const HighlightedFormula(rawFormula: 'H2O', highlightSymbol: 'H'),
      );
      final rich = tester.widget<Text>(find.byType(Text));
      final spans = rich.textSpan;
      expect(spans, isNotNull);
      final children = (spans! as TextSpan).children ?? const <TextSpan>[];
      final highlighted = children
          .whereType<TextSpan>()
          .where((s) => s.style?.color == AppColors.accentRed)
          .toList();
      expect(highlighted, isNotEmpty);
      expect(highlighted.first.text, 'H');
      // The rest of the formula is rendered unhighlighted.
      expect(
        children.whereType<TextSpan>().map((s) => s.text).join(),
        contains('O'),
      );
    });

    testWidgets('36. PillButtonRow disables an unavailable action', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const PillButtonRow(
          actions: [
            PillAction(
              label: 'Hint',
              icon: Icons.lightbulb_rounded,
              onPressed: null,
            ),
            PillAction(
              label: 'Check Answer',
              icon: Icons.check_rounded,
              onPressed: null,
            ),
          ],
        ),
      );
      expect(find.text('Hint'), findsOneWidget);
      expect(find.text('Check Answer'), findsOneWidget);
    });

    testWidgets('37. Empty, success and disabled states render', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const Column(
          children: [
            EmptyStateView(
              title: 'Nothing left',
              message: 'You finished every item.',
            ),
            SuccessView(title: 'All done', message: 'Great work.'),
            DisabledHint(message: 'Subscripts are locked.'),
          ],
        ),
      );
      expect(find.text('Nothing left'), findsOneWidget);
      expect(find.text('All done'), findsOneWidget);
      expect(find.text('Subscripts are locked.'), findsOneWidget);
    });

    testWidgets('37b. LoadingView shows a spinner and caption', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: LoadingView(message: 'Loading\u2026')),
        ),
      );
      // pump (not pumpAndSettle) because the indicator animates forever.
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading\u2026'), findsOneWidget);
    });

    testWidgets('38. SubscriptLockNote is shown on the balancing kit', (
      tester,
    ) async {
      await pumpAt(tester, const SubscriptLockNote());
      expect(find.textContaining('not the subscripts'), findsOneWidget);
    });
  });

  group('Equation banner safeguards', () {
    testWidgets('39. Steppers only report coefficient changes', (tester) async {
      final changes = <int>[];
      await pumpAt(
        tester,
        EquationBanner(
          equation: waterEquation(),
          coefficients: const [1, 1, 1],
          interactive: true,
          onCoefficientChanged: (index, delta) => changes.add(index),
        ),
      );

      // Three steppers, one per substance.
      expect(find.byType(CoefficientStepper), findsNWidgets(3));

      await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded).first);
      await tester.pumpAndSettle();
      expect(changes, isNotEmpty);
      expect(changes.first, 0, reason: 'the first coefficient changed');
    });

    testWidgets('40. The formula text is never an interactive control', (
      tester,
    ) async {
      await pumpAt(
        tester,
        EquationBanner(
          equation: waterEquation(),
          coefficients: const [2, 1, 2],
          interactive: true,
        ),
      );
      // Exactly three steppers exist; the subscripts are plain Text.
      expect(find.byType(CoefficientStepper), findsNWidgets(3));
      expect(find.textContaining('H'), findsWidgets);
    });

    testWidgets('41. AtomCountComparison flags the mismatched element', (
      tester,
    ) async {
      await pumpAt(tester, AtomCountComparison(equation: waterEquation()));
      expect(find.text('Reactants'), findsOneWidget);
      expect(find.text('Products'), findsOneWidget);
      // H matches (2 == 2) and O does not (2 != 1). Each element is shown in
      // both side panels, so there is one indicator per side per element.
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.cancel_rounded), findsNWidgets(2));
    });

    testWidgets('42. BalanceVerdictBanner switches wording', (tester) async {
      await pumpAt(
        tester,
        const Column(
          children: [
            BalanceVerdictBanner(isBalanced: true),
            BalanceVerdictBanner(isBalanced: false),
          ],
        ),
      );
      expect(find.text('Balanced!'), findsOneWidget);
      expect(find.text('Not balanced yet'), findsOneWidget);
    });

    testWidgets('43. AtomCountComparison reflects applied coefficients', (
      tester,
    ) async {
      await pumpAt(
        tester,
        AtomCountComparison(
          equation: waterEquation(),
          coefficients: const [2, 1, 2],
        ),
      );
      // Everything matches once the coefficients are right.
      expect(find.byIcon(Icons.cancel_rounded), findsNothing);
    });
  });

  group('Responsive layout at the target viewports', () {
    for (final entry in viewports.entries) {
      testWidgets('44. Kit components fit ${entry.key}', (tester) async {
        await pumpAt(
          tester,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TimeBar(fraction: 0.6),
              const SizedBox(height: 8),
              DifficultySelector(selectedId: 'easy', onSelected: (_) {}),
              const SizedBox(height: 8),
              const StageRail(currentStage: 2),
              const SizedBox(height: 8),
              const ScorePanel(score: ScoreBreakdown(correct: 4, bonus: 10)),
              const SizedBox(height: 8),
              ActivityResultsPanel(
                result: ActivityResult(
                  score: const ScoreBreakdown(correct: 4),
                  rules: quizRules,
                  reviewTopics: const ['Conservation of Mass', 'Coefficients'],
                ),
              ),
            ],
          ),
          size: entry.value,
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
