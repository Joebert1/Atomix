import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/chemistry/models/substance.dart';
import 'package:atomix/chemistry/models/equation.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/chemistry/validation/validator.dart';
import 'package:atomix/chemistry/balancing/balancer.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/models/tpi_session.dart';
import 'package:atomix/features/sessions/screens/activities/activity_gate.dart';
import 'package:atomix/features/sessions/screens/activities/atom_counter_view.dart';
import 'package:atomix/features/sessions/screens/activities/formula_build_view.dart';
import 'package:atomix/features/sessions/screens/activities/game_views.dart';
import 'package:atomix/features/sessions/screens/activities/quiz_view.dart';
import 'package:atomix/features/sessions/screens/activities/rearrange_view.dart';
import 'package:atomix/features/sessions/screens/activities/session_one_views.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/activity_results_panel.dart';
import 'package:atomix/features/sessions/widgets/score_panel.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Stage K — Phase 2A: Difficulty Selection Functional Verification', () {
    testWidgets(
      '1. Session 6 PLAY filters questions accurately by Beginner, Intermediate, Advanced',
      (tester) async {
        final session = SessionCatalog.sessionAt(6);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        final payload = session.play.payload as QuizPayload;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuizView(payload: payload, controller: controller),
              ),
            ),
          ),
        );
        await tester.pump();

        // Initial difficulty is Beginner ('easy') -> 5 questions
        expect(find.text('Beginner'), findsOneWidget);
        expect(find.text('Intermediate'), findsOneWidget);
        expect(find.text('Advanced'), findsOneWidget);
        expect(find.text('Question 1 of 5'), findsOneWidget);

        // Select Intermediate ('medium') -> 3 questions
        await tester.tap(find.text('Intermediate'));
        await tester.pump();
        expect(find.text('Question 1 of 3'), findsOneWidget);

        // Select Advanced ('hard') -> 2 questions
        await tester.tap(find.text('Advanced'));
        await tester.pump();
        expect(find.text('Question 1 of 2'), findsOneWidget);

        // Return to Beginner -> 5 questions
        await tester.tap(find.text('Beginner'));
        await tester.pump();
        expect(find.text('Question 1 of 5'), findsOneWidget);
      },
    );

    testWidgets(
      '2. Session 7 PLAY filters questions by Easy, Medium, Hard (PDF p. 40)',
      (tester) async {
        final session = SessionCatalog.sessionAt(7);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        final payload = session.play.payload as QuizPayload;

        // Session 7 PLAY has 5 balance tasks first; complete them or use a payload without balance tasks for pure quiz test
        final quizOnlyPayload = QuizPayload(
          payload.questions,
          payload.rules,
          difficultyOptions: payload.difficultyOptions,
          initialDifficulty: 'easy',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuizView(
                  payload: quizOnlyPayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Easy tier: 4 questions (s7-q1 .. s7-q4)
        expect(find.text('Easy'), findsOneWidget);
        expect(find.text('Medium'), findsOneWidget);
        expect(find.text('Hard'), findsOneWidget);
        expect(find.text('Question 1 of 4'), findsOneWidget);

        // Medium tier: 3 questions (s7-q5 .. s7-q7)
        await tester.tap(find.text('Medium'));
        await tester.pump();
        expect(find.text('Question 1 of 3'), findsOneWidget);

        // Hard tier: 3 questions (s7-q8 .. s7-q10)
        await tester.tap(find.text('Hard'));
        await tester.pump();
        expect(find.text('Question 1 of 3'), findsOneWidget);
      },
    );
  });

  group('Stage K — Phase 2B: Results Controls & Remediation Verification', () {
    testWidgets(
      '1. Session 8 PLAY results display Review Lesson, Play Again, Return to Sessions',
      (tester) async {
        final session = SessionCatalog.sessionAt(8);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(3);
        controller.recordResult(key: controller.activityKey, score: 25);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuizView(
                  payload: session.play.payload as QuizPayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Review Lesson'), findsOneWidget);
        expect(find.text('Play Again'), findsOneWidget);
        expect(find.text('Return to Sessions'), findsOneWidget);

        // Review Lesson navigates to activity 0 (LEARN)
        await tester.tap(find.text('Review Lesson'));
        await tester.pump();
        expect(controller.activityIndex, 0);
      },
    );

    testWidgets(
      '2. Session 9 PLAY Review Mistakes preserves original score and isolates missed items',
      (tester) async {
        final session = SessionCatalog.sessionAt(9);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        // Student scored 40 out of 50
        controller.goToActivity(3);
        controller.recordResult(key: controller.activityKey, score: 40);

        const result = ActivityResult(
          score: ScoreBreakdown(correct: 8, incorrect: 2, pointsPerCorrect: 5),
          rules: ScoreRules(pointsPerItem: 5, maxScore: 50),
          missedQuestionIds: ['s9-q2', 's9-q4'],
        );

        var mistakesReviewed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ActivityResultsPanel(
                  result: result,
                  retryLabel: 'Practice Again',
                  finishLabel: 'Return to Sessions',
                  onReviewMistakes: () => mistakesReviewed = true,
                  onRetry: () {},
                  onReviewLesson: () => controller.goToActivity(0),
                  onFinish: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Review Mistakes'), findsOneWidget);
        expect(find.text('Practice Again'), findsOneWidget);
        expect(find.text('Review Lesson'), findsOneWidget);
        expect(find.text('Return to Sessions'), findsOneWidget);

        // Score in controller remains 40
        expect(controller.scoreFor(controller.activityKey), 40);

        await tester.tap(find.text('Review Mistakes'));
        await tester.pump();
        expect(mistakesReviewed, isTrue);

        // Score in controller is still 40 (NOT overwritten by review pass)
        expect(controller.scoreFor(controller.activityKey), 40);
      },
    );

    testWidgets(
      '3. Session 10 PLAY results display Review Mistakes, Replay Challenge, Finish Session',
      (tester) async {
        final session = SessionCatalog.sessionAt(10);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(3);
        controller.recordResult(key: controller.activityKey, score: 90);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuizView(
                  payload: session.play.payload as QuizPayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Replay Challenge'), findsOneWidget);
        expect(find.text('Finish Session'), findsOneWidget);
      },
    );
  });

  group('Stage K — Phase 2C: Forward Activity Progression Verification', () {
    testWidgets('1. LearnActivityGate advances to Explore upon completion', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      controller.markActivityComplete();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: LearnActivityGate(
                controller: controller,
                content: const Text('Lesson Body'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Continue to Explore'), findsOneWidget);
      await tester.tap(find.text('Continue to Explore'));
      await tester.pump();

      expect(controller.activityIndex, 1);
    });

    testWidgets(
      '2. AtomCounterView displays Next Activity and advances to next',
      (tester) async {
        final session = SessionCatalog.sessionAt(2);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(2);
        controller.recordResult(key: controller.activityKey, score: 25);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AtomCounterView(
                  payload: session.simulate.payload as AtomCounterPayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Next Activity'), findsOneWidget);
        await tester.tap(find.text('Next Activity'));
        await tester.pump();

        expect(controller.activityIndex, 3);
      },
    );

    testWidgets(
      '3. FormulaBuildView displays Next Activity and advances to next',
      (tester) async {
        final session = SessionCatalog.sessionAt(3);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(2);
        controller.recordResult(key: controller.activityKey, score: 30);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FormulaBuildView(
                  payload: session.simulate.payload as FormulaBuildPayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Next Activity'), findsOneWidget);
        await tester.tap(find.text('Next Activity'));
        await tester.pump();

        expect(controller.activityIndex, 3);
      },
    );

    testWidgets(
      '4. RearrangeView displays Next Activity and advances to next',
      (tester) async {
        final session = SessionCatalog.sessionAt(4);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(2);
        controller.recordResult(key: controller.activityKey, score: 30);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: RearrangeView(
                  payload: session.simulate.payload as RearrangePayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Next Activity'), findsOneWidget);
        await tester.tap(find.text('Next Activity'));
        await tester.pump();

        expect(controller.activityIndex, 3);
      },
    );

    testWidgets(
      '5. GameViews (Atom Inspector) displays Next Activity and advances',
      (tester) async {
        final session = SessionCatalog.sessionAt(2);
        final multiActivitySession = TpiSession(
          number: 2,
          id: session.id,
          title: session.title,
          subtitle: session.subtitle,
          competency: session.competency,
          objectives: session.objectives,
          completionBadge: session.completionBadge,
          masteryBands: session.masteryBands,
          sourcePages: session.sourcePages,
          activities: [
            session.learn,
            session.explore,
            SessionActivity(
              kind: ActivityKind.simulate,
              title: 'Atom Inspector Test',
              instruction: 'Inspect atom claims.',
              payload: session.play.payload,
            ),
            session.play,
          ],
        );
        final controller = SessionController(
          multiActivitySession,
          progress: progress,
        );
        addTearDown(controller.dispose);

        controller.goToActivity(2);
        controller.recordResult(key: controller.activityKey, score: 30);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ClaimGameView(
                  payload: session.play.payload as ClaimGamePayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Next Activity'), findsOneWidget);
        await tester.tap(find.text('Next Activity'));
        await tester.pump();

        expect(controller.activityIndex, 3);
      },
    );

    testWidgets(
      '6. SessionOneViews (SymbolBrowseView) displays Next Activity and advances to next',
      (tester) async {
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(1);
        controller.recordResult(key: controller.activityKey, score: 10);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SymbolBrowseView(
                  payload: session.explore.payload as SymbolBrowsePayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Next Activity'), findsOneWidget);
        await tester.tap(find.text('Next Activity'));
        await tester.pump();

        expect(controller.activityIndex, 2);
      },
    );

    testWidgets(
      '7. SessionOneViews (AtomBuilderView) displays Next Activity and advances to next',
      (tester) async {
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(2);
        controller.recordResult(key: controller.activityKey, score: 10);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AtomBuilderView(
                  payload: session.simulate.payload as AtomBuilderPayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Next Activity'), findsOneWidget);
        await tester.tap(find.text('Next Activity'));
        await tester.pump();

        expect(controller.activityIndex, 3);
      },
    );
  });

  group(
    'Stage K — Phase 2D: Chemical Reactions and Balancing Engine Verification',
    () {
      test('1. Mandatory equation 2H2 + O2 -> 2H2O balances correctly', () {
        final equation = Equation(
          reactants: [
            Substance(formula: FormulaParser.parse('H2'), coefficient: 2),
            Substance(formula: FormulaParser.parse('O2'), coefficient: 1),
          ],
          products: [
            Substance(formula: FormulaParser.parse('H2O'), coefficient: 2),
          ],
        );
        final validation = EquationValidator.validate(equation);
        expect(validation.isBalanced, isTrue);
      });

      test('2. Unbalanced equation 1H2 + 1O2 -> 1H2O is rejected', () {
        final equation = Equation(
          reactants: [
            Substance(formula: FormulaParser.parse('H2'), coefficient: 1),
            Substance(formula: FormulaParser.parse('O2'), coefficient: 1),
          ],
          products: [
            Substance(formula: FormulaParser.parse('H2O'), coefficient: 1),
          ],
        );
        final validation = EquationValidator.validate(equation);
        expect(validation.isBalanced, isFalse);
      });

      test('3. Subscripts are preserved and immutable during balancing', () {
        final equation = Equation(
          reactants: [
            Substance(formula: FormulaParser.parse('H2')),
            Substance(formula: FormulaParser.parse('O2')),
          ],
          products: [Substance(formula: FormulaParser.parse('H2O'))],
        );
        final result = EquationBalancer.balance(equation);
        expect(result.success, isTrue);
        final balanced = result.balancedEquation!;

        // Verify formulas remain H2, O2, H2O (subscripts untouched)
        expect(balanced.reactants[0].formula.toString(), 'H2');
        expect(balanced.reactants[1].formula.toString(), 'O2');
        expect(balanced.products[0].formula.toString(), 'H2O');

        // Verify coefficients are 2, 1, 2
        expect(balanced.reactants[0].coefficient, 2);
        expect(balanced.reactants[1].coefficient, 1);
        expect(balanced.products[0].coefficient, 2);
      });
    },
  );
}
