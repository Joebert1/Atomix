import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/chemistry/models/formula.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/screens/activities/activity_gate.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/screens/activities/molecule_atom_counter.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/feedback_banner.dart';
import 'package:atomix/widgets/molecule_view.dart';

/// Stage E — tests for the three PDF gap fixes.
///
/// * PDF p. 15 (V-05): the "Available Molecules" tray is a real drag source and
///   the equation slots are real drop targets.
/// * PDF p. 35 (V-34): the "Quick Guide" panel.
/// * PDF p. 37 (V-36): the Reactants / Products pan labels.
void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  SessionController controllerFor(int n) =>
      SessionController(SessionCatalog.sessionAt(n), progress: progress);

  Future<SessionController> pumpActivity(
    WidgetTester tester,
    int session,
    int activity, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final s = SessionCatalog.sessionAt(session);
    final controller = controllerFor(session);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ActivityHost(
              activity: s.activities[activity],
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    return controller;
  }

  Future<void> tapWidget(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// A real press-move-release drag, the way a finger would do it.
  Future<void> dragTo(WidgetTester tester, Finder source, Finder target) async {
    await tester.ensureVisible(source);
    await tester.pump();
    final start = tester.getCenter(source);
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveTo(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 400));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Draggable molecule cards, in the order the source's tray lists them.
  Finder cardAt(int index) => find.byType(Draggable<Formula>).at(index);

  /// The equation slots: Reactant 1, Reactant 2, Product.
  Finder slotAt(int index) => find.byType(DragTarget<Formula>).at(index);

  bool advanceEnabled(WidgetTester tester) {
    final row = tester.widget<PillButtonRow>(find.byType(PillButtonRow));
    return row.actions.last.onPressed != null;
  }

  // ======================================================================
  // Priority 1 — Session 5 SIMULATE drag and drop (PDF p. 15, V-05)
  // ======================================================================

  group('Session 5 SIMULATE drag and drop (PDF p. 15, V-05)', () {
    RearrangePayload payload() =>
        SessionCatalog.sessionAt(5).simulate.payload as RearrangePayload;

    test('1. The screen states the source instruction', () {
      expect(payload().showMoleculeTray, isTrue);
      expect(payload().challenges, isNotEmpty);
    });

    testWidgets('2. The tray offers draggable cards and three drop slots', (
      tester,
    ) async {
      await pumpActivity(tester, 5, 2);

      expect(find.byType(Draggable<Formula>), findsNWidgets(8));
      expect(find.byType(DragTarget<Formula>), findsNWidgets(3));
      expect(
        find.text('Drag the molecules to complete the chemical equation.'),
        findsOneWidget,
      );
      expect(find.text('Drop here'), findsNWidgets(3));
      // The `? + ? → ?` strip starts empty.
      expect(find.text('?'), findsNWidgets(3));
      expect(advanceEnabled(tester), isFalse);
    });

    testWidgets('3. Dropping a reactant on its slot breaks that bond', (
      tester,
    ) async {
      await pumpActivity(tester, 5, 2);

      // Challenge 1 is 2H2 + O2 -> 2H2O, so the first reactant is 2H2 = 4 atoms.
      await dragTo(tester, cardAt(0), slotAt(0));

      expect(find.text('?'), findsNWidgets(2), reason: 'slot 1 is filled');
      expect(
        find.textContaining('Free atoms (4)'),
        findsOneWidget,
        reason: 'breaking 2H2 frees four hydrogen atoms',
      );
    });

    testWidgets('4. A molecule that does not belong is refused', (
      tester,
    ) async {
      await pumpActivity(tester, 5, 2);

      // Carbon belongs to challenge 3, not to this equation's first reactant.
      await dragTo(tester, cardAt(6), slotAt(0));

      expect(find.text('?'), findsNWidgets(3), reason: 'no slot accepted it');
      expect(find.textContaining('Free atoms (0)'), findsOneWidget);
      expect(advanceEnabled(tester), isFalse);
    });

    testWidgets('5. Dropping all three completes the reaction', (tester) async {
      await pumpActivity(tester, 5, 2);

      await dragTo(tester, cardAt(0), slotAt(0)); // H2  -> Reactant 1
      await dragTo(tester, cardAt(1), slotAt(1)); // O2  -> Reactant 2
      await dragTo(tester, cardAt(2), slotAt(2)); // H2O -> Product

      expect(find.text('?'), findsNothing);
      expect(
        find.textContaining('Free atoms (0)'),
        findsOneWidget,
        reason: 'every atom was used by the product',
      );
      expect(
        advanceEnabled(tester),
        isTrue,
        reason: 'a completed rebuild must enable the advance action',
      );
    });

    testWidgets('6. A product dropped before the bonds break is not accepted '
        'as complete', (tester) async {
      await pumpActivity(tester, 5, 2);

      await dragTo(tester, cardAt(2), slotAt(2));

      expect(find.text('?'), findsNWidgets(2));
      expect(
        advanceEnabled(tester),
        isFalse,
        reason: 'conservation is not satisfied until every bond is broken',
      );
    });

    testWidgets('7. Tapping a card is the accessible alternative to dragging', (
      tester,
    ) async {
      await pumpActivity(tester, 5, 2);

      await tapWidget(tester, cardAt(0));
      expect(find.text('?'), findsNWidgets(2));
      expect(find.textContaining('Free atoms (4)'), findsOneWidget);

      await tapWidget(tester, cardAt(1));
      await tapWidget(tester, cardAt(2));
      expect(find.text('?'), findsNothing);
      expect(advanceEnabled(tester), isTrue);
    });

    testWidgets('8. The original tap flow is untouched', (tester) async {
      await pumpActivity(tester, 5, 2);

      expect(find.textContaining('tap to break the bonds'), findsOneWidget);
      expect(find.text('Free atoms (0)'), findsOneWidget);

      final reactantTray = find
          .ancestor(
            of: find.textContaining('tap to break the bonds'),
            matching: find.byType(Column),
          )
          .first;
      await tapWidget(
        tester,
        find.descendant(of: reactantTray, matching: find.text('2H₂')),
      );
      expect(find.textContaining('Free atoms (4)'), findsOneWidget);

      // The drop board stays in step with the chip flow.
      expect(find.text('?'), findsNWidgets(2));
    });

    testWidgets('9. Reset empties the slots again', (tester) async {
      await pumpActivity(tester, 5, 2);

      await dragTo(tester, cardAt(0), slotAt(0));
      await dragTo(tester, cardAt(1), slotAt(1));
      await dragTo(tester, cardAt(2), slotAt(2));
      expect(find.text('?'), findsNothing);

      await tapWidget(tester, find.text('Reset'));
      expect(find.text('?'), findsNWidgets(3));
      expect(advanceEnabled(tester), isFalse);
    });

    testWidgets('10. Scoring still records through the shared path', (
      tester,
    ) async {
      final controller = await pumpActivity(tester, 5, 2);

      await dragTo(tester, cardAt(0), slotAt(0));
      await dragTo(tester, cardAt(1), slotAt(1));
      await dragTo(tester, cardAt(2), slotAt(2));
      await tapWidget(tester, find.text('Next Reaction'));

      expect(controller.isActivityComplete(controller.activityKey), isFalse);
      expect(find.text('Reaction 2 of 3'), findsOneWidget);
      expect(find.text('?'), findsNWidgets(3));
    });

    testWidgets('11. The board fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 5, 2, size: size);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Session 5 SIMULATE drag board at $size',
        );
      }
    });
  });

  // ======================================================================
  // Priority 2 — Session 7 EXPLORE Quick Guide (PDF p. 35, V-34)
  // ======================================================================

  group('Session 7 EXPLORE Quick Guide (PDF p. 35, V-34)', () {
    test('1. The five steps are transcribed from the reference', () {
      expect(MoleculeQuickGuide.steps, const [
        'Identify each element in the formula.',
        'Check the subscripts to count the atoms.',
        'If there is no subscript, count it as 1 atom.',
        'Multiply by the coefficient (if present).',
        'Compare the atoms on both sides.',
      ]);
    });

    testWidgets('2. The panel renders on the EXPLORE screen', (tester) async {
      await pumpActivity(tester, 7, 1);

      expect(find.byType(MoleculeQuickGuide), findsOneWidget);
      expect(find.text('Quick Guide'), findsOneWidget);
      for (final step in MoleculeQuickGuide.steps) {
        expect(find.text(step), findsOneWidget, reason: step);
      }
      // The numbering the source prints.
      for (var i = 1; i <= 5; i++) {
        expect(
          find.descendant(
            of: find.byType(MoleculeQuickGuide),
            matching: find.text('$i'),
          ),
          findsOneWidget,
          reason: 'step $i',
        );
      }
    });

    testWidgets('3. The guide coexists with the engine-derived counts', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 1);

      expect(find.text('Atoms on both sides:'), findsOneWidget);
      expect(find.text('2 = 2'), findsOneWidget);
      expect(find.text('2 = 1'), findsOneWidget);
      expect(find.text('Balanced'), findsOneWidget);
      expect(find.text('Not Balanced'), findsOneWidget);
    });

    testWidgets('4. It fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 7, 1, size: size);
        expect(tester.takeException(), isNull, reason: 'Quick Guide at $size');
        expect(find.byType(MoleculeQuickGuide), findsOneWidget);
      }
    });

    testWidgets('5. Classification and scoring still work end to end', (
      tester,
    ) async {
      final controller = await pumpActivity(tester, 7, 1);
      final data =
          SessionCatalog.sessionAt(7).explore.payload as ClassifyPayload;

      for (var i = 0; i < data.balanceItems.length; i++) {
        final item = data.balanceItems[i];
        await tapWidget(
          tester,
          find.text(item.isBalanced ? 'Balanced' : 'Not Balanced'),
        );
        expect(find.text('Correct!'), findsOneWidget, reason: item.id);
        final last = i == data.balanceItems.length - 1;
        await tapWidget(
          tester,
          find.text(last ? 'See results' : 'Next Equation'),
        );
      }

      expect(find.byType(ActivityCompleteView), findsOneWidget);
      expect(controller.isActivityComplete(controller.activityKey), isTrue);
      expect(
        controller.scoreFor(controller.activityKey),
        data.balanceItems.length * 5,
      );
    });
  });

  // ======================================================================
  // Priority 3 — Session 7 SIMULATE pan labels (PDF p. 37, V-36)
  // ======================================================================

  group('Session 7 SIMULATE pan labels (PDF p. 37, V-36)', () {
    BalanceSimPayload payload() =>
        SessionCatalog.sessionAt(7).simulate.payload as BalanceSimPayload;

    testWidgets('1. Both pans are labelled, as V-36 shows', (tester) async {
      await pumpActivity(tester, 7, 2);

      // One label pair from AtomCountComparison, one from the pan chips.
      expect(
        find.text('Reactants'),
        findsNWidgets(2),
        reason: 'the count panel and the pan are both labelled',
      );
      expect(find.text('Products'), findsNWidgets(2));
    });

    testWidgets('2. Pan captions still report the true atom counts', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 2);

      expect(find.text('H₂ (2 H atoms)'), findsOneWidget);
      expect(find.text('O₂ (2 O atoms)'), findsOneWidget);
      expect(find.text('H₂O (2 H atoms + 1 O atom)'), findsOneWidget);

      final stepper = find.byIcon(Icons.keyboard_arrow_up_rounded).at(0);
      await tester.ensureVisible(stepper);
      await tester.pump();
      await tester.tap(stepper);
      await tester.pump();
      final second = find.byIcon(Icons.keyboard_arrow_up_rounded).at(2);
      await tester.ensureVisible(second);
      await tester.pump();
      await tester.tap(second);
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('2H₂ (4 H atoms)'), findsOneWidget);
      expect(find.text('2H₂O (4 H atoms + 2 O atoms)'), findsOneWidget);
    });

    testWidgets('3. Coefficients are still the only editable part', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 2);

      final stepper = find.byIcon(Icons.keyboard_arrow_up_rounded).at(0);
      await tester.ensureVisible(stepper);
      await tester.pump();
      await tester.tap(stepper);
      await tester.pump(const Duration(milliseconds: 400));

      final spheres = tester
          .widgetList<AtomSphere>(find.byType(AtomSphere))
          .map((s) => s.symbol)
          .toList();
      // 2H2 + O2 -> H2O after one coefficient step: 6 H and 3 O.
      expect(spheres.where((s) => s == 'H'), hasLength(6));
      expect(spheres.where((s) => s == 'O'), hasLength(3));
    });

    testWidgets('4. Solving still uses the engine only', (tester) async {
      final controller = await pumpActivity(tester, 7, 2);
      final data = payload();
      final challenge = data.challenges.first;

      for (var slot = 0; slot < challenge.solutionCoefficients.length; slot++) {
        final steps = challenge.solutionCoefficients[slot] - 1;
        for (var n = 0; n < steps; n++) {
          final stepper = find.byIcon(Icons.keyboard_arrow_up_rounded).at(slot);
          await tester.ensureVisible(stepper);
          await tester.pump();
          await tester.tap(stepper);
          await tester.pump();
        }
      }
      await tester.pump(const Duration(milliseconds: 400));

      await tapWidget(tester, find.text('Check Answer'));
      expect(find.text('Balanced!'), findsWidgets);
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
    });

    testWidgets('5. It fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 7, 2, size: size);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Session 7 SIMULATE $size',
        );
      }
    });
  });
}
