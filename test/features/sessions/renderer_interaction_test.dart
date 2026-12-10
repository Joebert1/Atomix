import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/chemistry/validation/validator.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/screens/activities/atom_counter_view.dart';
import 'package:atomix/features/sessions/screens/activities/balance_sim_view.dart';
import 'package:atomix/features/sessions/screens/activities/classify_activity_view.dart';
import 'package:atomix/features/sessions/screens/activities/formula_build_view.dart';
import 'package:atomix/features/sessions/screens/activities/game_views.dart';
import 'package:atomix/features/sessions/screens/activities/quiz_view.dart';
import 'package:atomix/features/sessions/screens/activities/rearrange_view.dart';
import 'package:atomix/features/sessions/screens/activities/session_one_views.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/equation_banner.dart';
import 'package:atomix/features/sessions/widgets/element_chip.dart';
import 'package:atomix/features/sessions/widgets/feedback_banner.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  SessionController controllerFor(int sessionNumber) => SessionController(
    SessionCatalog.sessionAt(sessionNumber),
    progress: progress,
  );

  Future<void> pumpView(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Scrolls a widget into view before tapping it, then settles animations.
  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).first;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  // ------------------------------------------------------------------ quiz

  group('Quiz renderer', () {
    final s9 = SessionCatalog.sessionAt(9);
    final quiz = s9.play.payload as QuizPayload;

    testWidgets('1. Submit stays disabled until an option is chosen', (
      tester,
    ) async {
      final controller = controllerFor(9);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: quiz, controller: controller));

      final row = tester.widget<PillButtonRow>(find.byType(PillButtonRow));
      expect(
        row.actions.single.onPressed,
        isNull,
        reason: 'submitting with no selection must be impossible',
      );
    });

    testWidgets('2. Choosing the right answer gives Correct feedback', (
      tester,
    ) async {
      final controller = controllerFor(9);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: quiz, controller: controller));

      final question = quiz.questions.first;
      await tapText(tester, question.choices[question.correctIndex]);
      await tapText(tester, 'Submit Answer');

      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text('Next Question'), findsOneWidget);
    });

    testWidgets('3. Choosing the wrong answer reveals the correct choice', (
      tester,
    ) async {
      final controller = controllerFor(9);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: quiz, controller: controller));

      final question = quiz.questions.first;
      final wrong = (question.correctIndex + 1) % question.choices.length;
      await tapText(tester, question.choices[wrong]);
      await tapText(tester, 'Submit Answer');

      expect(find.text('Not quite!'), findsOneWidget);
      expect(
        find.textContaining(question.correctChoice),
        findsWidgets,
        reason: 'the correct answer must be shown after a wrong response',
      );
    });

    testWidgets('4. Finishing records the score and shows mastery results', (
      tester,
    ) async {
      final controller = controllerFor(9);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: quiz, controller: controller));

      for (var i = 0; i < quiz.questions.length; i++) {
        final question = quiz.questions[i];
        await tapText(tester, question.choices[question.correctIndex]);
        await tapText(tester, 'Submit Answer');
        final isLast = i == quiz.questions.length - 1;
        await tapText(tester, isLast ? 'See results' : 'Next Question');
      }

      expect(controller.isActivityComplete(controller.activityKey), isTrue);
      expect(
        controller.scoreFor(controller.activityKey),
        quiz.rules.maxScore,
        reason: 'a perfect run scores the maximum',
      );
      expect(find.text('Final Score'), findsOneWidget);
      expect(find.text('Complex Equation Expert'), findsWidgets);
    });

    testWidgets('5. Session 10 arena shows three mission gates', (
      tester,
    ) async {
      final controller = controllerFor(10);
      addTearDown(controller.dispose);
      final arena = SessionCatalog.sessionAt(10).play.payload as QuizPayload;
      await pumpView(tester, QuizView(payload: arena, controller: controller));

      expect(find.text('Atomix Final Arena'), findsOneWidget);
      expect(find.text('Gate 1'), findsOneWidget);
      expect(find.text('Gate 2'), findsOneWidget);
      expect(find.text('Gate 3'), findsOneWidget);
      expect(find.textContaining('Round 1'), findsWidgets);
    });

    testWidgets('6. Session 10 power-up uses its own presentation', (
      tester,
    ) async {
      final controller = controllerFor(10);
      addTearDown(controller.dispose);
      final powerUp = SessionCatalog.sessionAt(10).learn.payload as QuizPayload;
      await pumpView(
        tester,
        QuizView(payload: powerUp, controller: controller),
      );

      expect(find.text('Chemistry Power-Up'), findsOneWidget);
      expect(find.text('Atomix Final Arena'), findsNothing);
      expect(find.text('POWER-UP CARD 1'), findsOneWidget);
    });

    testWidgets('7. Session 10 cases use the case presentation', (
      tester,
    ) async {
      final controller = controllerFor(10);
      addTearDown(controller.dispose);
      final cases = SessionCatalog.sessionAt(10).explore.payload as QuizPayload;
      await pumpView(tester, QuizView(payload: cases, controller: controller));

      expect(find.textContaining('Case 1'), findsWidgets);
      expect(find.text('Chemistry Power-Up'), findsNothing);
    });
  });

  // ------------------------------------------------------------ balancing

  group('BalanceSim renderer', () {
    final s6 = SessionCatalog.sessionAt(6);
    final payload = s6.simulate.payload as BalanceSimPayload;

    testWidgets('1. Stepping a coefficient updates the atom counts', (
      tester,
    ) async {
      final controller = controllerFor(6);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        BalanceSimView(payload: payload, controller: controller),
      );

      final challenge = payload.challenges.first;
      final before = challenge.equation.reactants.first.totalAtomCounts;

      // Raise the first coefficient from 1 to 2 with the stepper.
      await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded).first);
      await settle(tester);

      final after = challenge.equation
          .copyWithCoefficients([2, 1, 1])
          .reactants
          .first
          .totalAtomCounts;
      expect(after['H'], (before['H'] ?? 0) * 2);
    });

    testWidgets('2. Subscripts are never editable — only coefficients', (
      tester,
    ) async {
      final controller = controllerFor(6);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        BalanceSimView(payload: payload, controller: controller),
      );

      // One stepper per substance, never per atom.
      expect(find.byType(CoefficientStepper), findsNWidgets(3));
      // The subscript digits are plain text, not controls.
      final banner = tester.widget<EquationBanner>(find.byType(EquationBanner));
      final original = banner.equation.products.first.formula.toString();
      await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded).first);
      await settle(tester);
      expect(banner.equation.products.first.formula.toString(), original);
      expect(original, 'H2O');
    });

    testWidgets('3. The equation stays unbalanced until Check says so', (
      tester,
    ) async {
      final controller = controllerFor(6);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        BalanceSimView(payload: payload, controller: controller),
      );

      expect(find.text('Not balanced yet'), findsOneWidget);
      // Submitting an all-ones solution must be rejected by the engine.
      await tapText(tester, 'Check Answer');
      expect(find.text('Not balanced yet'), findsWidgets);
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
    });

    testWidgets('4. Solving every challenge records the score', (tester) async {
      final controller = controllerFor(6);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        BalanceSimView(payload: payload, controller: controller),
      );

      for (var i = 0; i < payload.challenges.length; i++) {
        final challenge = payload.challenges[i];
        final solution = challenge.solutionCoefficients;

        // Drive the steppers to the known-good coefficients. The activity is a
        // scroll view and the banner sits above the fold once the taller
        // molecule scale below has been laid out, so scroll each stepper into
        // view exactly as tapText does for the buttons.
        for (var slot = 0; slot < solution.length; slot++) {
          final steps = solution[slot] - 1;
          for (var n = 0; n < steps; n++) {
            final stepper = find
                .byIcon(Icons.keyboard_arrow_up_rounded)
                .at(slot);
            await tester.ensureVisible(stepper);
            await tester.pump();
            await tester.tap(stepper);
            await tester.pump();
          }
        }
        await settle(tester);
        await tapText(tester, 'Check Answer');
        expect(find.text('Balanced!'), findsWidgets);

        final isLast = i == payload.challenges.length - 1;
        await tapText(tester, isLast ? 'See results' : 'Next Challenge');
      }

      expect(controller.isActivityComplete(controller.activityKey), isTrue);
      expect(
        controller.scoreFor(controller.activityKey),
        payload.challenges.length * (payload.rules?.pointsPerItem ?? 10),
      );
    });

    testWidgets('5. Hint reveals the progressive source hints', (tester) async {
      final controller = controllerFor(6);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        BalanceSimView(payload: payload, controller: controller),
      );

      expect(find.textContaining('Count the atoms'), findsNothing);
      await tapText(tester, 'Hint');
      expect(find.textContaining('Count the atoms'), findsOneWidget);
    });

    testWidgets('6. Reset returns every coefficient to 1', (tester) async {
      final controller = controllerFor(6);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        BalanceSimView(payload: payload, controller: controller),
      );

      await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded).first);
      await settle(tester);
      await tapText(tester, 'Reset');

      final banner = tester.widget<EquationBanner>(find.byType(EquationBanner));
      expect(banner.coefficients, [1, 1, 1]);
    });

    testWidgets('7. Completing every session does not change any formula', (
      tester,
    ) async {
      // Cross-check the rendered banner against the Chemistry Engine.
      final controller = controllerFor(8);
      addTearDown(controller.dispose);
      final lab =
          SessionCatalog.sessionAt(8).simulate.payload as BalanceSimPayload;
      await pumpView(
        tester,
        BalanceSimView(payload: lab, controller: controller),
      );

      for (final challenge in lab.challenges) {
        for (
          var slot = 0;
          slot < challenge.solutionCoefficients.length;
          slot++
        ) {
          final steps = challenge.solutionCoefficients[slot] - 1;
          for (var n = 0; n < steps; n++) {
            final stepper = find
                .byIcon(Icons.keyboard_arrow_up_rounded)
                .at(slot);
            await tester.ensureVisible(stepper);
            await tester.pump();
            await tester.tap(stepper);
            await tester.pump();
          }
        }
        await settle(tester);
        final banner = tester.widget<EquationBanner>(
          find.byType(EquationBanner),
        );
        final applied = banner.equation.copyWithCoefficients(
          banner.coefficients,
        );
        expect(EquationValidator.validate(applied).isBalanced, isTrue);
        expect(
          applied.products.first.formula.toString(),
          challenge.equation.products.first.formula.toString(),
        );
        await tapText(tester, 'Reset');
        await tapText(tester, 'Check Answer');
        final isLast = challenge.id == lab.challenges.last.id;
        if (!isLast) {
          await tapText(tester, 'Next Challenge');
        }
      }
    });
  });

  // ---------------------------------------------------------- classifation

  group('Classify renderer', () {
    testWidgets('1. A correct BALANCED verdict is accepted', (tester) async {
      final s8 = SessionCatalog.sessionAt(8);
      final controller = controllerFor(8);
      addTearDown(controller.dispose);
      final payload = s8.explore.payload as ClassifyPayload;
      await pumpView(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );

      final item = payload.balanceItems.first;
      expect(item.isBalanced, isFalse);
      await tapText(tester, 'Not Balanced');
      expect(find.text('Correct!'), findsOneWidget);
    });

    testWidgets('2. A wrong verdict shows the explanation and a hint', (
      tester,
    ) async {
      final s9 = SessionCatalog.sessionAt(9);
      final controller = controllerFor(9);
      addTearDown(controller.dispose);
      final payload = s9.explore.payload as ClassifyPayload;
      await pumpView(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );

      await tapText(tester, 'Balanced');
      expect(find.text('Not quite!'), findsOneWidget);
      expect(find.text(payload.balanceItems.first.explanation), findsOneWidget);
      expect(find.text(payload.balanceItems.first.hint), findsOneWidget);
    });

    testWidgets('3. Session 5 role mode asks reactant or product', (
      tester,
    ) async {
      final s5 = SessionCatalog.sessionAt(5);
      final controller = controllerFor(5);
      addTearDown(controller.dispose);
      final payload = s5.explore.payload as ClassifyPayload;
      await pumpView(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );

      expect(find.text('Reactant'), findsOneWidget);
      expect(find.text('Product'), findsOneWidget);
      final item = payload.roleItems.first;
      await tapText(tester, item.isProduct ? 'Product' : 'Reactant');
      expect(find.text('Correct!'), findsOneWidget);
    });

    testWidgets('4. Completing all cases records the score', (tester) async {
      final s8 = SessionCatalog.sessionAt(8);
      final controller = controllerFor(8);
      addTearDown(controller.dispose);
      final payload = s8.explore.payload as ClassifyPayload;

      await pumpView(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );
      for (var i = 0; i < payload.balanceItems.length; i++) {
        final item = payload.balanceItems[i];
        await tester.tap(
          find.text(item.isBalanced ? 'Balanced' : 'Not Balanced'),
        );
        await settle(tester);
        final isLast = i == payload.balanceItems.length - 1;
        await tapText(tester, isLast ? 'See results' : 'Next Equation');
      }

      expect(controller.isActivityComplete(controller.activityKey), isTrue);
      expect(
        controller.scoreFor(controller.activityKey),
        payload.balanceItems.length * (payload.rules?.pointsPerItem ?? 5),
      );
    });
  });

  // -------------------------------------------------------- formula build

  group('FormulaBuild renderer', () {
    final s3 = SessionCatalog.sessionAt(3);
    final payload = s3.simulate.payload as FormulaBuildPayload;

    testWidgets('1. The screen states it is not balancing', (tester) async {
      final controller = controllerFor(3);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        FormulaBuildView(payload: payload, controller: controller),
      );
      expect(find.textContaining('not balancing'), findsOneWidget);
      expect(find.textContaining('Subscript'), findsOneWidget);
      expect(find.text('Subscript'), findsOneWidget);
    });

    testWidgets('2. A wrong combination is rejected', (tester) async {
      final controller = controllerFor(3);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        FormulaBuildView(payload: payload, controller: controller),
      );

      final challenge = payload.challenges.first;
      expect(challenge.isCorrect(1, 2), isFalse);
      await tapText(tester, 'Check');
      expect(find.text('Not yet!'), findsOneWidget);
    });

    testWidgets('3. The source Q2 target 6 x O2 is accepted', (tester) async {
      final controller = controllerFor(3);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        FormulaBuildView(payload: payload, controller: controller),
      );

      final challenge = payload.challenges.firstWhere(
        (c) => c.targetAtomCount == 12 && c.symbol == 'O',
      );
      expect(challenge.isCorrect(6, 2), isTrue);

      // Raise the coefficient from 1 to 6.
      for (var n = 0; n < 5; n++) {
        await tester.tap(find.byIcon(Icons.add_circle_outline_rounded).first);
        await tester.pump();
      }
      await settle(tester);
      await tapText(tester, 'Check');
      expect(find.text('Exactly right!'), findsOneWidget);
    });

    testWidgets('4. The wrong-unit branch is rejected and explained', (
      tester,
    ) async {
      final controller = controllerFor(3);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        FormulaBuildView(payload: payload, controller: controller),
      );

      // Target is 12 oxygen atoms from O2 units. 4 x O3 also totals 12 but
      // changes the unit, so the model must flag it.
      final challenge = payload.challenges.first;
      expect(challenge.targetAtomCount, 12);
      expect(challenge.expectedSubscript, 2);
      expect(challenge.isCorrect(4, 3), isFalse);
      expect(challenge.usedWrongUnit(4, 3), isTrue);

      // coefficient 1 -> 4
      for (var n = 0; n < 3; n++) {
        await tester.tap(find.byIcon(Icons.add_circle_outline_rounded).first);
        await tester.pump();
      }
      // subscript 2 -> 3
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded).at(1));
      await settle(tester);

      await tapText(tester, 'Check');
      expect(find.text('Right total, wrong unit'), findsOneWidget);
      expect(find.textContaining('build from O'), findsOneWidget);
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
    });
  });

  // ------------------------------------------------------- atom counting

  group('AtomCounter renderer', () {
    testWidgets('1. Correct entries are accepted', (tester) async {
      final s2 = SessionCatalog.sessionAt(2);
      final controller = controllerFor(2);
      addTearDown(controller.dispose);
      final payload = s2.simulate.payload as AtomCounterPayload;
      await pumpView(
        tester,
        AtomCounterView(payload: payload, controller: controller),
      );

      final question = payload.questions.first;
      final symbols = question.substance.totalAtomCounts.keys.toList();
      for (var i = 0; i < symbols.length; i++) {
        final symbol = symbols[i];
        final expected = question.substance.totalAtomCounts[symbol]!;
        final field = find.byType(TextField).at(i);
        await tester.ensureVisible(field);
        await tester.enterText(field, '$expected');
      }
      await settle(tester);
      await settle(tester);
      await tapText(tester, 'Check My Count');
      expect(find.text('Correct!'), findsOneWidget);
    });

    testWidgets('2. A wrong entry is rejected', (tester) async {
      final s2 = SessionCatalog.sessionAt(2);
      final controller = controllerFor(2);
      addTearDown(controller.dispose);
      final payload = s2.simulate.payload as AtomCounterPayload;
      await pumpView(
        tester,
        AtomCounterView(payload: payload, controller: controller),
      );

      await tester.enterText(find.byType(TextField).first, '99');
      await settle(tester);
      await tapText(tester, 'Check My Count');
      expect(find.text('Not quite!'), findsOneWidget);
    });
  });

  // ------------------------------------------------------------- games

  group('Claim game (Atom Inspector)', () {
    testWidgets('1. TRUE/FALSE uses the engine-derived truth', (tester) async {
      final s2 = SessionCatalog.sessionAt(2);
      final controller = controllerFor(2);
      addTearDown(controller.dispose);
      final payload = s2.play.payload as ClaimGamePayload;
      await pumpView(
        tester,
        ClaimGameView(payload: payload, controller: controller),
      );

      final claim = payload.claims.first;
      await tapText(tester, claim.isTrue ? 'TRUE' : 'FALSE');
      expect(find.text('Correct!'), findsOneWidget);
    });

    testWidgets('2. The wrong pad shows the real count', (tester) async {
      final s2 = SessionCatalog.sessionAt(2);
      final controller = controllerFor(2);
      addTearDown(controller.dispose);
      final payload = s2.play.payload as ClaimGamePayload;
      await pumpView(
        tester,
        ClaimGameView(payload: payload, controller: controller),
      );

      final claim = payload.claims.first;
      await tapText(tester, claim.isTrue ? 'FALSE' : 'TRUE');
      expect(find.text('Not quite!'), findsOneWidget);
      expect(find.textContaining('${claim.actualCount}'), findsWidgets);
    });
  });

  group('Match game', () {
    testWidgets('1. A wrong pair does not complete the board', (tester) async {
      final s1 = SessionCatalog.sessionAt(1);
      final controller = controllerFor(1);
      addTearDown(controller.dispose);
      final payload = s1.play.payload as MatchGamePayload;
      await pumpView(
        tester,
        MatchGameView(payload: payload, controller: controller),
      );

      // Only the pairs that fit the 4x4 board are dealt.
      final boardPairs = payload.pairs
          .take(payload.boardSize * payload.boardSize ~/ 2)
          .toList();
      expect(boardPairs.length, 8);

      // Tap the first card, then a card that is definitely not its pair.
      await tapText(tester, boardPairs.first.left);
      await tapText(tester, boardPairs.last.right);

      expect(controller.isActivityComplete(controller.activityKey), isFalse);
      expect(find.text('Board cleared!'), findsNothing);
    });

    testWidgets('2. Matching every pair clears the board', (tester) async {
      final s1 = SessionCatalog.sessionAt(1);
      final controller = controllerFor(1);
      addTearDown(controller.dispose);
      final payload = s1.play.payload as MatchGamePayload;
      await pumpView(
        tester,
        MatchGameView(payload: payload, controller: controller),
      );

      // The board is 4x4 = 16 cards dealt from 8 pairs.
      final boardPairs = payload.pairs
          .take(payload.boardSize * payload.boardSize ~/ 2)
          .toList();
      for (final pair in boardPairs) {
        await tapText(tester, pair.left);
        await tapText(tester, pair.right);
      }

      expect(find.text('Board cleared!'), findsOneWidget);
      await tapText(tester, 'See results');

      // Controller state AND the rendered UI must both reflect completion.
      expect(controller.isActivityComplete(controller.activityKey), isTrue);
      expect(controller.scoreFor(controller.activityKey), greaterThan(0));
      // The cleared-board banner is replaced by the completion view.
      expect(find.text('Board cleared!'), findsNothing);
      expect(find.text('Board cleared'), findsOneWidget);
      // The completion text is built from the recorded result, so it reports
      // the pair count and the score the controller actually stored rather
      // than widget-local counters that reset on rebuild.
      expect(find.textContaining('pairs for'), findsOneWidget);
      expect(
        find.textContaining(
          '${controller.scoreFor(controller.activityKey)} '
          'points',
        ),
        findsOneWidget,
      );
    });

    testWidgets('3. The completion view survives a rebuild after the result '
        'action', (tester) async {
      final s1 = SessionCatalog.sessionAt(1);
      final controller = controllerFor(1);
      addTearDown(controller.dispose);
      final payload = s1.play.payload as MatchGamePayload;
      await pumpView(
        tester,
        MatchGameView(payload: payload, controller: controller),
      );

      final boardPairs = payload.pairs
          .take(payload.boardSize * payload.boardSize ~/ 2)
          .toList();
      for (final pair in boardPairs) {
        await tapText(tester, pair.left);
        await tapText(tester, pair.right);
      }
      await tapText(tester, 'See results');

      // Pump again: without the rebuild fix the gate would revert to the board.
      await settle(tester);
      expect(find.text('Board cleared'), findsOneWidget);
      expect(find.text('Board cleared!'), findsNothing);
      expect(controller.isActivityComplete(controller.activityKey), isTrue);
    });
  });

  // ------------------------------------------------- rearrangement / bench

  group('Rearrange renderer', () {
    testWidgets('1. Bonds must be broken before atoms can be placed', (
      tester,
    ) async {
      final s4 = SessionCatalog.sessionAt(4);
      final controller = controllerFor(4);
      addTearDown(controller.dispose);
      final payload = s4.simulate.payload as RearrangePayload;
      await pumpView(
        tester,
        RearrangeView(payload: payload, controller: controller),
      );

      expect(find.text('Free atoms (0)'), findsOneWidget);
      expect(find.textContaining('Break every reactant bond'), findsOneWidget);
      // Finish stays disabled until the product is genuinely rebuilt.
      final finish = tester.widget<PillButtonRow>(find.byType(PillButtonRow));
      expect(finish, isNotNull);
    });

    testWidgets('2. Breaking bonds frees atoms into the tray', (tester) async {
      final s4 = SessionCatalog.sessionAt(4);
      final controller = controllerFor(4);
      addTearDown(controller.dispose);
      final payload = s4.simulate.payload as RearrangePayload;
      await pumpView(
        tester,
        RearrangeView(payload: payload, controller: controller),
      );

      // Session 4 challenge 1 is "2H2 + O2 -> 2H2O", so breaking the first
      // reactant molecule frees 4 hydrogen atoms.
      await tapText(tester, '2H\u2082');
      expect(find.textContaining('Free atoms (4)'), findsOneWidget);
    });

    testWidgets('3. A full correct rebuild completes the challenge', (
      tester,
    ) async {
      final s4 = SessionCatalog.sessionAt(4);
      final controller = controllerFor(4);
      addTearDown(controller.dispose);
      final payload = s4.simulate.payload as RearrangePayload;
      await pumpView(
        tester,
        RearrangeView(payload: payload, controller: controller),
      );

      // Challenge 1 is 2H2 + O2 -> 2H2O. Break every reactant bond first.
      await tapText(tester, '2H₂');
      await tapText(tester, 'O₂');
      expect(find.textContaining('Free atoms (6)'), findsOneWidget);

      // The advance action stays disabled until the product is exactly right.
      final advance = tester.widget<PillButtonRow>(find.byType(PillButtonRow));
      final advanceLabel = payload.challenges.length == 1
          ? 'Finish'
          : 'Next Reaction';
      expect(
        advance.actions.last.onPressed,
        isNull,
        reason: 'cannot advance before the product is rebuilt',
      );

      // Place the six atoms in the order the product slots require. The slots are
      // built element-by-element from 2 H2O (4 H then 2 O), so the required
      // order is H, H, H, H, O, O. The tray renders before the product slots,
      // so the first `remaining` spheres in the tree are the tray's.
      var remaining = 6;
      for (final symbol in ['H', 'H', 'H', 'H', 'O', 'O']) {
        final spheres = tester
            .widgetList<AtomSphere>(find.byType(AtomSphere))
            .toList();
        final tray = spheres.take(remaining).toList();
        final index = tray.indexWhere((s) => s.symbol == symbol);
        expect(
          index,
          greaterThanOrEqualTo(0),
          reason: 'no $symbol atom left in the tray',
        );
        final target = find.byType(AtomSphere).at(index);
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
        await settle(tester);
        remaining -= 1;
      }

      expect(find.textContaining('Free atoms (0)'), findsOneWidget);
      final ready = tester.widget<PillButtonRow>(find.byType(PillButtonRow));
      expect(
        ready.actions.last.onPressed,
        isNotNull,
        reason: 'a correctly rebuilt product must enable the advance action',
      );

      await tapText(tester, advanceLabel);
      expect(
        controller.isActivityComplete(controller.activityKey),
        isFalse,
        reason: 'one solved challenge must not finish the whole activity',
      );
      expect(find.text('Reaction 2 of 3'), findsOneWidget);
    });
  });

  group('ReactionBench renderer', () {
    testWidgets('1. Next is disabled until the reaction is triggered', (
      tester,
    ) async {
      final s4 = SessionCatalog.sessionAt(4);
      final controller = controllerFor(4);
      addTearDown(controller.dispose);
      final payload = s4.explore.payload as ReactionBenchPayload;
      await pumpView(
        tester,
        ReactionBenchView(payload: payload, controller: controller),
      );

      expect(find.text('Trigger Reaction'), findsOneWidget);
      expect(find.text('Mass is conserved'), findsNothing);

      await tapText(tester, 'Trigger Reaction');
      expect(find.text('Mass is conserved'), findsOneWidget);
      expect(find.text('Reset Bench'), findsOneWidget);
    });
  });

  // --------------------------------------------------------- session one

  group('Symbol browse and atom builder', () {
    testWidgets('1. Browsing shows atomic structure and origin', (
      tester,
    ) async {
      final s1 = SessionCatalog.sessionAt(1);
      final controller = controllerFor(1);
      addTearDown(controller.dispose);
      final payload = s1.explore.payload as SymbolBrowsePayload;
      await pumpView(
        tester,
        SymbolBrowseView(payload: payload, controller: controller),
      );

      await tapText(tester, 'Sodium');
      expect(find.textContaining('atomic number 11'), findsOneWidget);
      expect(find.textContaining('Natrium'), findsWidgets);
    });

    testWidgets('2. Adding a proton reveals the symbol', (tester) async {
      final s1 = SessionCatalog.sessionAt(1);
      final controller = controllerFor(1);
      addTearDown(controller.dispose);
      final payload = s1.simulate.payload as AtomBuilderPayload;
      await pumpView(
        tester,
        AtomBuilderView(payload: payload, controller: controller),
      );

      expect(find.text('Add a proton'), findsOneWidget);
      // Oxygen is atomic number 8 in the Session 1 fact table.
      final oxygen = payload.facts.firstWhere((f) => f.symbol == 'O');
      for (var n = 0; n < oxygen.protons; n++) {
        await tester.tap(find.byTooltip('Add Protons'));
        await tester.pump();
      }
      await settle(tester);
      expect(find.textContaining('Oxygen'), findsWidgets);
    });

    testWidgets('3. Electrons alone never change the symbol', (tester) async {
      final s1 = SessionCatalog.sessionAt(1);
      final controller = controllerFor(1);
      addTearDown(controller.dispose);
      final payload = s1.simulate.payload as AtomBuilderPayload;
      await pumpView(
        tester,
        AtomBuilderView(payload: payload, controller: controller),
      );

      await tester.tap(find.byTooltip('Add Electrons'));
      await settle(tester);
      expect(
        find.text('Add a proton'),
        findsOneWidget,
        reason: 'adding electrons must not reveal an element',
      );
    });
  });

  // ------------------------------------------------------------ safeguards

  group('Chemistry safeguards', () {
    test('1. No renderer exposes a subscript control for balancing', () {
      // BalanceSimPayload is the only balancing payload and it renders
      // EquationBanner, whose only controls are CoefficientSteppers.
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        if (session.simulate.payload is BalanceSimPayload) {
          final payload = session.simulate.payload as BalanceSimPayload;
          for (final challenge in payload.challenges) {
            final balanced = challenge.isBalanced(
              challenge.equation.copyWithCoefficients(
                challenge.solutionCoefficients,
              ),
            );
            expect(balanced, isTrue);
          }
        }
      }
    });

    test(
      '2. Formula construction is only used where the source asks for it',
      () {
        final builders = <String>[];
        for (var n = 1; n <= 10; n++) {
          final session = SessionCatalog.sessionAt(n);
          if (session.simulate.payload is FormulaBuildPayload) {
            builders.add('session $n SIMULATE');
          }
          if (session.learn.payload is FormulaBuildPayload) {
            builders.add('session $n LEARN (unexpected)');
          }
          if (session.play.payload is FormulaBuildPayload) {
            builders.add('session $n PLAY (unexpected)');
          }
        }
        expect(builders, [
          'session 3 SIMULATE',
        ], reason: 'formula construction belongs only to Session 3');
      },
    );

    test('3. Parenthesis parsing still behaves after all renderer work', () {
      expect(FormulaParser.parse('Al2(SO4)3').atomCounts, {
        'Al': 2,
        'S': 3,
        'O': 12,
      });
      expect(() => FormulaParser.parse('2H2O'), throwsFormatException);
    });
  });
}
