import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/chemistry/models/equation.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/screens/activities/balance_task_runner.dart';
import 'package:atomix/features/sessions/screens/activities/quiz_view.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/equation_banner.dart';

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

  QuizPayload play() => SessionCatalog.sessionAt(7).play.payload as QuizPayload;

  Future<void> pumpView(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).first;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Raises every coefficient slot to the value the source's equation needs.
  Future<void> solveCurrent(WidgetTester tester, List<int> coefficients) async {
    for (var slot = 0; slot < coefficients.length; slot++) {
      for (var i = 1; i < coefficients[slot]; i++) {
        final stepper = find.byIcon(Icons.keyboard_arrow_up_rounded).at(slot);
        await tester.ensureVisible(stepper);
        await tester.pump();
        await tester.tap(stepper);
        await tester.pumpAndSettle();
      }
    }
  }

  /// Page 37 prints these five equations and no solutions. The correct
  /// coefficients follow uniquely from the Law of Conservation of Mass.
  const solutions = <String, List<int>>{
    'H2 + O2 -> H2O': [2, 1, 2],
    'Na + Cl2 -> NaCl': [2, 1, 2],
    'Mg + O2 -> MgO': [2, 1, 2],
    'Fe + O2 -> Fe2O3': [4, 3, 2],
    'N2 + H2 -> NH3': [1, 3, 2],
  };

  String keyOf(Equation equation) =>
      '${equation.reactants.map((s) => s.formula.toString()).join(' + ')}'
      ' -> '
      '${equation.products.map((s) => s.formula.toString()).join(' + ')}';

  group('Session 7 PLAY balance tasks (PDF p. 37)', () {
    test('1. All five printed sample questions are present in order', () {
      expect(play().balanceTasks.map((t) => t.title), [
        'Balance: H₂ + O₂ → H₂O',
        'Balance: Na + Cl₂ → NaCl',
        'Balance: Mg + O₂ → MgO',
        'Balance: Fe + O₂ → Fe₂O₃',
        'Balance: N₂ + H₂ → NH₃',
      ]);
    });

    test('2. Each task is exactly the equation the page prints', () {
      expect(play().balanceTasks.map((t) => keyOf(t.equation)), solutions.keys);
    });

    test('3. The engine accepts the conservation answer for every task', () {
      for (final task in play().balanceTasks) {
        expect(
          task.isBalanced(
            task.equation.copyWithCoefficients(
              solutions[keyOf(task.equation)]!,
            ),
          ),
          isTrue,
          reason: task.title,
        );
      }
    });

    test('4. Every task starts unbalanced, as the page prints them', () {
      for (final task in play().balanceTasks) {
        expect(task.isBalanced(task.equation), isFalse, reason: task.title);
      }
    });

    test('5. Page 37 prints no hints, so none are supplied', () {
      for (final task in play().balanceTasks) {
        expect(task.hints, isEmpty, reason: task.title);
      }
    });

    test('6. No other session invents balance tasks', () {
      for (var i = 1; i <= 10; i++) {
        final payload = SessionCatalog.sessionAt(i).play.payload;
        if (payload is QuizPayload) {
          expect(
            payload.balanceTasks.length,
            i == 7 ? 5 : 0,
            reason: 'session $i',
          );
        }
      }
    });

    test('7. The multiple-choice bank and its score are untouched', () {
      expect(play().questions, hasLength(10));
      expect(play().rules.pointsPerItem, 5);
      expect(play().rules.maxScore, 50);
    });

    test('8. The instruction now describes both phases', () {
      expect(
        SessionCatalog.sessionAt(7).play.instruction,
        'Balance five equations, then test your understanding with ten '
        'questions.',
      );
    });
  });

  group('Session 7 PLAY balance phase (widget)', () {
    testWidgets('1. The phase opens before any question is shown', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: play(), controller: controller));

      expect(find.text('Make the Atoms Equal'), findsOneWidget);
      expect(find.textContaining('Balance each equation'), findsOneWidget);
      expect(find.byType(CoefficientStepper), findsNWidgets(3));
      expect(find.text('Submit Answer'), findsNothing);
    });

    testWidgets('2. An unbalanced equation is rejected and blocks progress', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: play(), controller: controller));

      await tapText(tester, 'Check Answer');

      expect(find.text('Not balanced yet'), findsWidgets);
      // The phase is still running: no question options have appeared.
      expect(find.text('Submit Answer'), findsNothing);
      expect(find.byType(CoefficientStepper), findsNWidgets(3));
    });

    testWidgets('3. Balancing all five unlocks the ten questions', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: play(), controller: controller));

      final tasks = play().balanceTasks;
      for (var i = 0; i < tasks.length; i++) {
        final task = tasks[i];
        await solveCurrent(tester, solutions[keyOf(task.equation)]!);
        await tapText(tester, 'Check Answer');
        expect(
          find.text('Balanced!'),
          findsWidgets,
          reason: '${task.title} (task ${i + 1})',
        );
        await tapText(
          tester,
          i == tasks.length - 1 ? 'Start Questions' : 'Next Equation',
        );
      }

      expect(find.byType(CoefficientStepper), findsNothing);
      expect(find.text('Submit Answer'), findsOneWidget);
      expect(find.textContaining('Question 1'), findsWidgets);
    });

    testWidgets('4. Balance tasks never change a formula string', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: play(), controller: controller));

      final banner = tester.widget<EquationBanner>(find.byType(EquationBanner));
      final original = banner.equation.reactants.first.formula.toString();

      await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded).first);
      await tester.pumpAndSettle();

      expect(banner.equation.reactants.first.formula.toString(), original);
      expect(original, 'H2');
    });

    testWidgets('5. The balance phase shows no point tally', (tester) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: play(), controller: controller));

      // Page 37 prints a point value for the ten questions only.
      expect(find.textContaining('points'), findsNothing);
    });

    testWidgets('6. An already-recorded activity still shows its results', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      controller.recordResult(key: controller.activityKey, score: 50);
      await pumpView(tester, QuizView(payload: play(), controller: controller));

      expect(find.text('Make the Atoms Equal'), findsNothing);
      expect(find.byType(CoefficientStepper), findsNothing);
    });

    testWidgets('7. Progress is reported after the balance phase', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(tester, QuizView(payload: play(), controller: controller));

      final tasks = play().balanceTasks;
      for (var i = 0; i < tasks.length - 1; i++) {
        final task = tasks[i];
        await solveCurrent(tester, solutions[keyOf(task.equation)]!);
        await tapText(tester, 'Check Answer');
        await tapText(tester, 'Next Equation');
      }

      final last = tasks.last;
      await solveCurrent(tester, solutions[keyOf(last.equation)]!);
      await tapText(tester, 'Check Answer');

      // The tally is reported by the runner, before the handover.
      expect(find.text('5 balanced'), findsOneWidget);

      await tapText(tester, 'Start Questions');
      expect(find.text('5 balanced'), findsNothing);
    });
  });

  group('BalanceTaskRunner reuse (Session 6 SIMULATE path)', () {
    testWidgets('1. An unfinished task advances by label, not by completion', (
      tester,
    ) async {
      await pumpView(
        tester,
        BalanceTaskRunner(
          challenges: play().balanceTasks,
          pointsPerTask: 0,
          showScore: false,
          taskNoun: 'Equation',
          nextLabel: 'Next Equation',
          finishLabel: 'Start Questions',
        ),
      );

      await tapText(tester, 'Check Answer');
      expect(find.text('Next Equation'), findsOneWidget);
    });
  });

  group('Session 7 SIMULATE is unaffected (PDF pp. 36-37)', () {
    test('1. It keeps its own five practice-example challenges', () {
      final sim =
          SessionCatalog.sessionAt(7).simulate.payload as BalanceSimPayload;

      expect(sim.challenges.map((c) => c.id), [
        's7-b1',
        's7-b2',
        's7-b3',
        's7-b4',
        's7-b5',
      ]);
    });

    test(
      '2. The PLAY list is the printed Page 37 list, not the Page 35 one',
      () {
        // Mg + O2 -> MgO is printed only on page 37.
        expect(
          play().balanceTasks.map((t) => keyOf(t.equation)),
          contains('Mg + O2 -> MgO'),
        );
        expect(
          (SessionCatalog.sessionAt(7).simulate.payload as BalanceSimPayload)
              .challenges
              .map((t) => keyOf(t.equation)),
          isNot(contains('Mg + O2 -> MgO')),
        );
      },
    );
  });
}
