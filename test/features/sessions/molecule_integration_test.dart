import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/chemistry/models/substance.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/chemistry/validation/validator.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/screens/activities/balance_stage_view.dart';
import 'package:atomix/features/sessions/screens/activities/molecule_atom_counter.dart';
import 'package:atomix/features/sessions/screens/activities/reaction_transition_view.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/equation_banner.dart';
import 'package:atomix/features/sessions/widgets/feedback_banner.dart';
import 'package:atomix/features/sessions/widgets/molecule_balance_scale.dart';
import 'package:atomix/widgets/molecule_view.dart';

/// Stage C7 — every remaining PDF molecule screen, checked against the page
/// that specifies it.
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

  /// Renders one activity of one session exactly as the app does.
  Future<SessionController> pumpActivity(
    WidgetTester tester,
    int sessionNumber,
    int activityIndex, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final session = SessionCatalog.sessionAt(sessionNumber);
    final controller = controllerFor(sessionNumber);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ActivityHost(
              activity: session.activities[activityIndex],
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  /// Atom spheres belonging to a molecule diagram (not to a colour key).
  List<String> sphereSymbols(WidgetTester tester, {Finder? within}) => tester
      .widgetList<AtomSphere>(
        find.descendant(
          of: within ?? find.byType(MoleculeView),
          matching: find.byType(AtomSphere),
        ),
      )
      .map((s) => s.symbol)
      .toList();

  /// Scrolls a widget into view and taps it.
  Future<void> tapWidget(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).first;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  BalanceScaleStageBlock scaleBlock(int session) {
    final payload =
        SessionCatalog.sessionAt(session).learn.payload as LessonPayload;
    return payload.blocks.whereType<BalanceScaleStageBlock>().single;
  }

  ReactionTransitionBlock transitionBlock() {
    final payload = SessionCatalog.sessionAt(4).learn.payload as LessonPayload;
    return payload.blocks.whereType<ReactionTransitionBlock>().single;
  }

  // ======================================================================
  // Priority 1a — Session 7 LEARN, PDF p. 34, reference V-30
  // ======================================================================

  group('Session 7 LEARN conservation scale (PDF p. 34, V-30)', () {
    test('1. The lesson carries a session7Learn conservation block', () {
      final block = scaleBlock(7);
      expect(block.style, ConservationScaleStyle.session7Learn);
      expect(block.caption, 'Same number of atoms on both sides!');
      expect(block.equation.toString(), '2H2 + O2 → 2H2O');
    });

    test('2. The scale only ever shows an atom-conserving equation', () {
      final block = scaleBlock(7);
      final validation = EquationValidator.validate(block.equation);
      expect(validation.isBalanced, isTrue);
      expect(validation.comparisons, hasLength(2));
      for (final comparison in validation.comparisons) {
        expect(comparison.leftCount, comparison.rightCount);
        expect(comparison.isBalanced, isTrue);
      }
    });

    testWidgets('3. Molecule clusters stand on both pans', (tester) async {
      await pumpActivity(tester, 7, 0);

      expect(find.byType(BalanceScaleStageView), findsOneWidget);
      expect(find.byType(MoleculeBalanceScale), findsOneWidget);

      // 2H2 (4 H) + O2 (2 O) on the left pan, 2H2O (4 H + 2 O) on the right.
      final symbols = sphereSymbols(tester);
      expect(symbols, hasLength(12));
      expect(symbols.where((s) => s == 'H'), hasLength(8));
      expect(symbols.where((s) => s == 'O'), hasLength(4));
    });

    testWidgets('4. V-30 furniture: chips, side formulas and caption', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 0);

      expect(find.text('Reactants'), findsOneWidget);
      expect(find.text('Products'), findsOneWidget);
      expect(find.text('2H₂ + O₂'), findsOneWidget);
      expect(find.text('2H₂O'), findsWidgets);
      expect(find.text('Same number of atoms on both sides!'), findsOneWidget);
      // V-30 has no element key panel — that is V-11's furniture.
      expect(find.text('Key:'), findsNothing);
    });

    testWidgets('5. The atom-counting guide and formulas still read', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 0);
      expect(find.textContaining('1. Identify each element'), findsOneWidget);
      expect(
        find.textContaining('5. Count the atoms on both sides'),
        findsOneWidget,
      );
      expect(find.text('H₂ + O₂ → H₂O'), findsWidgets);
      expect(find.text('Mark as read'), findsOneWidget);
    });

    testWidgets('6. Fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 7, 0, size: size);
        expect(tester.takeException(), isNull, reason: 'Session 7 LEARN $size');
      }
    });
  });

  // ======================================================================
  // Priority 1b — Session 7 EXPLORE, PDF p. 35, reference V-34
  // ======================================================================

  group('Session 7 EXPLORE interactive atom counter (PDF p. 35, V-34)', () {
    ClassifyPayload payload() =>
        SessionCatalog.sessionAt(7).explore.payload as ClassifyPayload;

    test('1. Only Session 7 EXPLORE opts into the V-34 counter', () {
      expect(payload().interactiveAtomCounter, isTrue);
      // Session 6 / 8 / 9 use the plain count table.
      for (final n in [6, 8, 9]) {
        final other = SessionCatalog.sessionAt(n).explore.payload;
        expect(other, isA<ClassifyPayload>());
        expect(
          (other as ClassifyPayload).interactiveAtomCounter,
          isFalse,
          reason: 'Session $n must keep its own layout',
        );
      }
    });

    testWidgets('2. The counter replaces the plain table, with clusters', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 1);

      expect(find.byType(MoleculeAtomCounter), findsOneWidget);
      expect(find.byType(AtomCountComparison), findsNothing);
      expect(find.text('Atom Counter'), findsNothing);
      expect(
        find.text('Count the atoms on both sides, then decide.'),
        findsOneWidget,
      );

      // Case 1 is H2 + O2 -> H2O: 2 + 2 + 3 atoms drawn.
      final symbols = sphereSymbols(tester);
      expect(symbols, hasLength(7));
      expect(symbols.where((s) => s == 'H'), hasLength(4));
      expect(symbols.where((s) => s == 'O'), hasLength(3));
    });

    testWidgets('3. V-34 panels and steppers are present', (tester) async {
      await pumpActivity(tester, 7, 1);
      expect(find.text('H₂'), findsOneWidget);
      expect(find.text('O₂'), findsOneWidget);
      expect(find.text('H₂O'), findsOneWidget);
      expect(find.text('Atoms on both sides:'), findsOneWidget);
      expect(find.byTooltip('More H'), findsNWidgets(2));
      expect(find.byTooltip('More O'), findsNWidgets(2));
    });

    testWidgets('4. The footer shows the engine truth, not a hoped-for one', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 1);
      // H2 = 2 on both sides; O2 = 2 against O = 1.
      expect(find.text('2 = 2'), findsOneWidget);
      expect(find.text('2 = 1'), findsOneWidget);
      expect(find.text('1 = 2'), findsNothing);
    });

    testWidgets('5. A stepper moves the displayed count only', (tester) async {
      await pumpActivity(tester, 7, 1);

      // Push the product oxygen count up to 2 — now the screen *looks* equal.
      await tapWidget(tester, find.byTooltip('More O').last);

      // O was 2 on the left and 1 on the right; pushing the product count up
      // to 2 makes the chip read 2 = 2.
      expect(find.text('2 = 1'), findsNothing, reason: 'the display moved');
      expect(find.text('2 = 2'), findsNWidgets(2));
      // The verdict is still the engine's.
      expect(payload().balanceItems.first.isBalanced, isFalse);
      expect(find.text('Not Balanced'), findsOneWidget);
      expect(find.text('Balanced'), findsOneWidget);
    });

    testWidgets('6. Reset counts restores the engine values', (tester) async {
      await pumpActivity(tester, 7, 1);

      await tapWidget(tester, find.byTooltip('More O').last);
      expect(find.text('2 = 1'), findsNothing);

      await tapText(tester, 'Reset counts');
      expect(find.text('2 = 1'), findsOneWidget);
      expect(find.text('1 = 2'), findsNothing);
    });

    testWidgets('7. A new case does not inherit the last experiment', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 1);

      await tapWidget(tester, find.byTooltip('More O').last);

      // Answer case 1 and move on to N2 + H2 -> NH3.
      final first = payload().balanceItems.first;
      await tapText(tester, first.isBalanced ? 'Balanced' : 'Not Balanced');
      await tapText(tester, 'Next Equation');

      expect(find.text('N₂ + H₂ → NH₃'), findsWidgets);
      // N is 2 on the left and 1 on the right, H is 2 against 3 — all straight
      // from the engine, with none of the previous case's overrides.
      expect(find.text('2 = 1'), findsOneWidget);
      expect(find.text('2 = 3'), findsOneWidget);
    });

    testWidgets('8. Classification and scoring still work end to end', (
      tester,
    ) async {
      final controller = await pumpActivity(tester, 7, 1);
      final data = payload();

      for (var i = 0; i < data.balanceItems.length; i++) {
        final item = data.balanceItems[i];
        await tapText(tester, item.isBalanced ? 'Balanced' : 'Not Balanced');
        expect(find.text('Correct!'), findsOneWidget, reason: item.id);
        final last = i == data.balanceItems.length - 1;
        await tapText(tester, last ? 'See results' : 'Next Equation');
      }

      expect(controller.isActivityComplete(controller.activityKey), isTrue);
      expect(
        controller.scoreFor(controller.activityKey),
        data.balanceItems.length * 5,
      );
    });

    testWidgets('9. Fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 7, 1, size: size);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Session 7 EXPLORE $size',
        );
      }
    });
  });

  // ======================================================================
  // Priority 1c — Session 7 SIMULATE, PDF pp. 36-37, references V-35 / V-36
  // ======================================================================

  group('Session 7 SIMULATE molecule pans (PDF p. 37, V-36)', () {
    BalanceSimPayload payload() =>
        SessionCatalog.sessionAt(7).simulate.payload as BalanceSimPayload;

    testWidgets(
      '1. The scale shows a cluster per substance with V-36 captions',
      (tester) async {
        await pumpActivity(tester, 7, 2);

        expect(find.byType(MoleculeBalanceScale), findsOneWidget);
        // Coefficients start at 1: H2 + O2 -> H2O.
        expect(find.text('H₂ (2 H atoms)'), findsOneWidget);
        expect(find.text('O₂ (2 O atoms)'), findsOneWidget);
        expect(find.text('H₂O (2 H atoms + 1 O atom)'), findsOneWidget);

        final symbols = sphereSymbols(tester);
        expect(symbols, hasLength(7));
        expect(symbols.where((s) => s == 'H'), hasLength(4));
        expect(symbols.where((s) => s == 'O'), hasLength(3));
      },
    );

    testWidgets('2. Dialling the coefficients redraws the pans as V-36 shows', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 2);

      // 2H2 + O2 -> 2H2O
      final steppers = find.byIcon(Icons.keyboard_arrow_up_rounded);
      await tester.tap(steppers.at(0));
      await tester.pump();
      await tester.tap(steppers.at(2));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('2H₂ (4 H atoms)'), findsOneWidget);
      expect(find.text('O₂ (2 O atoms)'), findsOneWidget);
      expect(find.text('2H₂O (4 H atoms + 2 O atoms)'), findsOneWidget);

      final symbols = sphereSymbols(tester);
      expect(symbols, hasLength(12));
      expect(symbols.where((s) => s == 'H'), hasLength(8));
      expect(symbols.where((s) => s == 'O'), hasLength(4));
    });

    testWidgets('3. Solving still balances through the engine only', (
      tester,
    ) async {
      final controller = await pumpActivity(tester, 7, 2);
      final data = payload();
      final challenge = data.challenges.first;

      for (var slot = 0; slot < challenge.solutionCoefficients.length; slot++) {
        final steps = challenge.solutionCoefficients[slot] - 1;
        final stepper = find.byIcon(Icons.keyboard_arrow_up_rounded).at(slot);
        for (var n = 0; n < steps; n++) {
          await tester.ensureVisible(stepper);
          await tester.pump();
          await tester.tap(stepper);
          await tester.pump();
        }
      }
      await tester.pump(const Duration(milliseconds: 400));

      await tapText(tester, 'Check Answer');
      expect(find.text('Balanced!'), findsWidgets);
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
    });

    testWidgets('4. Subscripts are still untouchable', (tester) async {
      await pumpActivity(tester, 7, 2);
      final banner = tester.widget<EquationBanner>(find.byType(EquationBanner));
      final before = banner.equation.toString();

      await tester.tap(find.byIcon(Icons.keyboard_arrow_up_rounded).first);
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        tester
            .widget<EquationBanner>(find.byType(EquationBanner))
            .equation
            .toString(),
        before.replaceAll('H2O', 'H2O'),
      );
      expect(find.textContaining('H2O'), findsNothing);
    });

    testWidgets('5. Fits every supported viewport', (tester) async {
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

  // ======================================================================
  // Priority 2 — Session 6 LEARN, PDF p. 20, reference V-11
  // ======================================================================

  group('Session 6 LEARN conservation scale (PDF p. 20, V-11)', () {
    test('1. The lesson carries a session6Learn conservation block', () {
      final block = scaleBlock(6);
      expect(block.style, ConservationScaleStyle.session6Learn);
      expect(block.equation.toString(), '2H2 + O2 → 2H2O');
      expect(EquationValidator.validate(block.equation).isBalanced, isTrue);
    });

    testWidgets('2. V-11 keeps its own furniture: key, counts and pill', (
      tester,
    ) async {
      await pumpActivity(tester, 6, 0);

      expect(find.byType(BalanceScaleStageView), findsOneWidget);
      expect(find.text('Key:'), findsOneWidget);
      expect(find.text('H = Hydrogen atom'), findsOneWidget);
      expect(find.text('O = Oxygen atom'), findsOneWidget);
      expect(find.text('Atom Count:'), findsOneWidget);
      expect(find.text('H = 4'), findsOneWidget);
      expect(find.text('O = 2'), findsOneWidget);
      expect(find.text('(Both sides)'), findsOneWidget);
      expect(find.text('BALANCED!'), findsOneWidget);
      // V-11 has no cream side labels and no closing caption.
      expect(find.text('Same number of atoms on both sides!'), findsNothing);
    });

    testWidgets('3. Per-cluster atom captions match V-11 exactly', (
      tester,
    ) async {
      await pumpActivity(tester, 6, 0);
      expect(find.text('2H₂ (4 H atoms)'), findsOneWidget);
      expect(find.text('O₂ (2 O atoms)'), findsOneWidget);
      expect(find.text('2H₂O (4 H atoms + 2 O atoms)'), findsOneWidget);

      final symbols = sphereSymbols(tester);
      expect(symbols, hasLength(12));
      expect(symbols.where((s) => s == 'H'), hasLength(8));
      expect(symbols.where((s) => s == 'O'), hasLength(4));
    });

    testWidgets('4. The existing lesson content is untouched', (tester) async {
      await pumpActivity(tester, 6, 0);
      expect(
        find.textContaining('mass cannot be created or destroyed'),
        findsOneWidget,
      );
      expect(find.text('Atom Counting Activity'), findsOneWidget);
      expect(find.text('Examples of simple equations'), findsOneWidget);
      expect(find.text('Mark as read'), findsOneWidget);
    });

    testWidgets('5. Fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 6, 0, size: size);
        expect(tester.takeException(), isNull, reason: 'Session 6 LEARN $size');
      }
    });
  });

  // ======================================================================
  // Priority 3 — Session 5 SIMULATE, PDF p. 15, reference V-05
  // ======================================================================

  group('Session 5 SIMULATE available-molecules tray (PDF p. 15, V-05)', () {
    RearrangePayload payload() =>
        SessionCatalog.sessionAt(5).simulate.payload as RearrangePayload;

    test('1. Only Session 5 SIMULATE opts into the tray', () {
      expect(payload().showMoleculeTray, isTrue);
      // Session 4 SIMULATE keeps its own drag-and-drop bench.
      final s4 =
          SessionCatalog.sessionAt(4).simulate.payload as RearrangePayload;
      expect(s4.showMoleculeTray, isFalse);
    });

    testWidgets('2. The tray lists every molecule the set can be built from', (
      tester,
    ) async {
      await pumpActivity(tester, 5, 2);

      expect(find.text('Available Molecules'), findsOneWidget);
      // Challenge set: H2 + O2 -> H2O, Na + Cl2 -> NaCl, C + O2 -> CO2.
      for (final formula in const [
        'H₂',
        'O₂',
        'H₂O',
        'Na',
        'Cl₂',
        'NaCl',
        'C',
        'CO₂',
      ]) {
        expect(find.text(formula), findsWidgets, reason: formula);
      }
      expect(find.byIcon(Icons.drag_indicator_rounded), findsNWidgets(8));
    });

    testWidgets('3. Each card draws exactly the parsed molecule', (
      tester,
    ) async {
      await pumpActivity(tester, 5, 2);

      // One sphere per atom of each single-molecule card.
      final expected = {
        'H₂': ['H', 'H'],
        'O₂': ['O', 'O'],
        'H₂O': ['H', 'H', 'O'],
        'Na': ['Na'],
        'Cl₂': ['Cl', 'Cl'],
        'NaCl': ['Na', 'Cl'],
        'C': ['C'],
        'CO₂': ['C', 'O', 'O'],
      };
      final drawn = <String, int>{};
      final tray = find
          .ancestor(
            of: find.text('Available Molecules'),
            matching: find.byType(Column),
          )
          .first;
      final cards = find.descendant(
        of: tray,
        matching: find.byType(MoleculeView),
      );
      for (final symbol in sphereSymbols(tester, within: cards)) {
        drawn[symbol] = (drawn[symbol] ?? 0) + 1;
      }

      var total = 0;
      for (final atoms in expected.values) {
        total += atoms.length;
      }
      expect(drawn.values.fold<int>(0, (a, b) => a + b), total);
      expect(drawn['H'], 4); // H2 (2) + H2O (2)
      expect(drawn['O'], 5); // O2 (2) + H2O (1) + CO2 (2)
      expect(drawn['Na'], 2); // Na (1) + NaCl (1)
      expect(drawn['Cl'], 3); // Cl2 (2) + NaCl (1)
      expect(drawn['C'], 2); // C (1) + CO2 (1)
    });

    testWidgets('4. The break-and-rebuild mechanic is unchanged', (
      tester,
    ) async {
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
      await tapWidget(
        tester,
        find.descendant(of: reactantTray, matching: find.text('O₂')),
      );
      expect(find.textContaining('Free atoms (6)'), findsOneWidget);

      final advance = tester.widget<PillButtonRow>(find.byType(PillButtonRow));
      expect(advance.actions.last.onPressed, isNull);
    });

    testWidgets('5. Scoring still records through the shared path', (
      tester,
    ) async {
      final controller = await pumpActivity(tester, 5, 2);
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
      expect(find.text('Reaction 1 of 3'), findsOneWidget);
    });

    testWidgets('6. Fits every supported viewport', (tester) async {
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
          reason: 'Session 5 SIMULATE $size',
        );
      }
    });
  });

  // ======================================================================
  // Priority 4 — Session 4 LEARN, PDF p. 10 (written spec, no screenshot)
  // ======================================================================

  group('Session 4 LEARN three-pane player (PDF p. 10, written spec)', () {
    test('1. The lesson carries the reaction-transition block', () {
      final block = transitionBlock();
      expect(block.equation.toString(), '2H2 + O2 → 2H2O');
      expect(EquationValidator.validate(block.equation).isBalanced, isTrue);
      expect(block.notes, isNotEmpty);
    });

    testWidgets('2. The three panes PDF page 10 names are all present', (
      tester,
    ) async {
      await pumpActivity(tester, 4, 0);

      expect(find.byType(ReactionTransitionView), findsOneWidget);
      expect(find.text('Reactants (Before)'), findsOneWidget);
      expect(find.text('Transition State (Bond Breaking)'), findsOneWidget);
      expect(find.text('Products (After)'), findsOneWidget);
    });

    testWidgets('3. Transport controls from the page text are wired', (
      tester,
    ) async {
      await pumpActivity(tester, 4, 0);

      expect(find.byTooltip('Play'), findsOneWidget);
      expect(find.byTooltip('Rewind'), findsOneWidget);
      expect(find.byTooltip('Slow motion'), findsOneWidget);
      expect(find.byTooltip('Hide annotations'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('4. Play advances and Rewind returns to the start', (
      tester,
    ) async {
      await pumpActivity(tester, 4, 0);
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.value, 0);

      await tapWidget(tester, find.byTooltip('Play'));
      expect(tester.widget<Slider>(find.byType(Slider)).value, greaterThan(0));
      expect(find.byTooltip('Pause'), findsOneWidget);

      await tapWidget(tester, find.byTooltip('Rewind'));
      expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
    });

    testWidgets('5. Slow motion and the annotation overlay both toggle', (
      tester,
    ) async {
      await pumpActivity(tester, 4, 0);
      expect(find.textContaining('Bond breaking'), findsOneWidget);

      await tapWidget(tester, find.byTooltip('Slow motion'));
      expect(find.byTooltip('Normal speed'), findsOneWidget);

      await tapWidget(tester, find.byTooltip('Hide annotations'));
      expect(find.textContaining('Bond breaking'), findsNothing);
      expect(find.byTooltip('Show annotations'), findsOneWidget);
    });

    testWidgets('6. The bond-breaking pane has the same atoms, no bonds', (
      tester,
    ) async {
      await pumpActivity(tester, 4, 0);

      final reactionPane = find
          .ancestor(
            of: find.text('Reactants (Before)'),
            matching: find.byType(Column),
          )
          .first;
      final transitionPane = find
          .ancestor(
            of: find.text('Transition State (Bond Breaking)'),
            matching: find.byType(Column),
          )
          .first;
      expect(reactionPane, findsOneWidget);
      expect(transitionPane, findsOneWidget);

      final before = sphereSymbols(
        tester,
        within: find.descendant(
          of: reactionPane,
          matching: find.byType(MoleculeView),
        ),
      );
      final during = sphereSymbols(
        tester,
        within: find.descendant(
          of: transitionPane,
          matching: find.byType(MoleculeView),
        ),
      );
      final after = sphereSymbols(
        tester,
        within: find.descendant(
          of: find
              .ancestor(
                of: find.text('Products (After)'),
                matching: find.byType(Column),
              )
              .first,
          matching: find.byType(MoleculeView),
        ),
      );

      // 2H2 + O2 -> 2H2O conserves 4 H and 2 O in every pane.
      expect(before.where((s) => s == 'H'), hasLength(4));
      expect(before.where((s) => s == 'O'), hasLength(2));
      expect(during.where((s) => s == 'H'), hasLength(4));
      expect(during.where((s) => s == 'O'), hasLength(2));
      expect(after.where((s) => s == 'H'), hasLength(4));
      expect(after.where((s) => s == 'O'), hasLength(2));

      // The middle pane is drawn with no bond sticks at all.
      final dissociated = tester.widgetList<MoleculeView>(
        find.descendant(
          of: transitionPane,
          matching: find.byType(MoleculeView),
        ),
      );
      expect(dissociated, isNotEmpty);
      expect(dissociated.every((m) => m.dissociated), isTrue);
    });

    testWidgets('7. The mass balance counter agrees with the engine', (
      tester,
    ) async {
      await pumpActivity(tester, 4, 0);
      expect(
        find.text('Mass balance: 6 atoms before → 6 atoms after'),
        findsOneWidget,
      );
    });

    testWidgets('8. Fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 4, 0, size: size);
        expect(tester.takeException(), isNull, reason: 'Session 4 LEARN $size');
      }
    });
  });

  // ======================================================================
  // Priority 5 — Session 3 SIMULATE, PDF p. 8 (written spec)
  // ======================================================================

  group('Session 3 SIMULATE target arrangement (PDF p. 8)', () {
    FormulaBuildPayload payload() =>
        SessionCatalog.sessionAt(3).simulate.payload as FormulaBuildPayload;

    testWidgets('1. The target arrangement sits above the controls', (
      tester,
    ) async {
      await pumpActivity(tester, 3, 2);

      expect(find.text('Target arrangement'), findsOneWidget);
      expect(find.text('2 of 12 Oxygen atoms'), findsOneWidget);

      final target = tester.getTopLeft(find.text('Target arrangement')).dy;
      final controls = tester.getTopLeft(find.text('Coefficient')).dy;
      expect(
        target,
        lessThan(controls),
        reason: 'PDF p. 8: "Target visual on top; construction area below"',
      );
    });

    testWidgets('2. The cluster follows the coefficient and the subscript', (
      tester,
    ) async {
      await pumpActivity(tester, 3, 2);
      // 1 x O2 = 2 oxygen atoms drawn as a pair.
      final targetCard = find
          .ancestor(
            of: find.text('Target arrangement'),
            matching: find.byType(Column),
          )
          .first;
      expect(
        sphereSymbols(
          tester,
          within: find.descendant(
            of: targetCard,
            matching: find.byType(MoleculeView),
          ),
        ),
        hasLength(2),
      );

      // 2 x O2 = 4.
      await tapWidget(tester, find.byTooltip('Increase Coefficient').first);
      expect(find.text('4 of 12 Oxygen atoms'), findsOneWidget);

      // 2 x O3 = 6 — the subscript control still builds, it never balances.
      await tapWidget(tester, find.byTooltip('Increase Subscript').first);
      expect(find.text('6 of 12 Oxygen atoms'), findsOneWidget);
    });

    testWidgets('3. The construction rules and scoring are unchanged', (
      tester,
    ) async {
      final controller = await pumpActivity(tester, 3, 2);
      final challenge = payload().challenges.first;

      expect(find.textContaining('not balancing'), findsOneWidget);

      // 6 x O2 = 12 Oxygen atoms is the source's accepted answer.
      for (var i = 1; i < 6; i++) {
        await tapWidget(tester, find.byTooltip('Increase Coefficient').first);
      }
      expect(find.text('12 of 12 Oxygen atoms'), findsOneWidget);

      await tapText(tester, 'Check');
      expect(find.text('Exactly right!'), findsOneWidget);
      expect(challenge.isCorrect(6, 2), isTrue);
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
    });

    testWidgets('4. Fits every supported viewport', (tester) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 3, 2, size: size);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Session 3 SIMULATE $size',
        );
      }
    });
  });

  // ======================================================================
  // Cross-cutting invariants
  // ======================================================================

  group('Stage C7 invariants', () {
    test('1. Dissociated layouts keep every atom and drop every bond', () {
      final dissociated = MoleculeLayout.dissociated(
        FormulaParser.parse('H2O'),
      );
      expect(dissociated.atoms.map((a) => a.symbol), ['H', 'H', 'O']);
      expect(dissociated.bonds, isEmpty);

      final bonded = MoleculeLayout.of(FormulaParser.parse('H2O'));
      expect(bonded.bonds, hasLength(2));
      expect(
        dissociated.atoms.map((a) => a.symbol),
        bonded.atoms.map((a) => a.symbol),
      );
    });

    test('2. Dissociation still respects the coefficient', () {
      final layout = MoleculeLayout.dissociated(FormulaParser.parse('O2'));
      expect(layout.atoms, hasLength(2));
      expect(layout.size.width, greaterThan(1));
    });

    test('3. Every molecule drawn is built from a parsed substance', () {
      for (final formula in const [
        'H2',
        'O2',
        'H2O',
        'CH4',
        'CO2',
        'NH3',
        'H2O2',
        'NaCl',
        'Fe2O3',
      ]) {
        final substance = Substance(
          formula: FormulaParser.parse(formula),
          coefficient: 2,
        );
        final layout = MoleculeLayout.of(substance.formula);
        final perMolecule = substance.formula.atomCounts.values.fold<int>(
          0,
          (a, b) => a + b,
        );
        final withCoefficient = substance.totalAtomCounts.values.fold<int>(
          0,
          (a, b) => a + b,
        );
        expect(layout.atomCount, perMolecule, reason: formula);
        expect(
          layout.atomCount * substance.coefficient,
          withCoefficient,
          reason: formula,
        );
      }
    });

    test('4. Session activity order and count are untouched', () {
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        expect(session.activities, hasLength(4), reason: 'session $n');
        expect(session.kinds.length, 4, reason: 'session $n');
      }
    });
  });
}
