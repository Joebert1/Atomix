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
import 'package:atomix/features/sessions/screens/activities/molecule_stage_view.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/widgets/molecule_view.dart';

void main() {
  Substance molecule(String formula, [int coefficient = 1]) => Substance(
    formula: FormulaParser.parse(formula),
    coefficient: coefficient,
  );

  /// Atom symbols in the order the widget draws them.
  List<String> drawnSymbols(WidgetTester tester) => tester
      .widgetList<AtomSphere>(find.byType(AtomSphere))
      .map((sphere) => sphere.symbol)
      .toList();

  group('MoleculeLayout geometry (PDF p. 13 ball-and-stick shapes)', () {
    test('1. H₂O is bent with both hydrogens bonded to the oxygen', () {
      final layout = MoleculeLayout.of(FormulaParser.parse('H2O'));

      expect(layout.atoms.map((a) => a.symbol), ['H', 'H', 'O']);
      expect(layout.bonds, hasLength(2), reason: 'water has two O-H bonds');

      final oxygen = layout.atoms[2].center;
      final hydrogens = [layout.atoms[0].center, layout.atoms[1].center];
      for (final hydrogen in hydrogens) {
        expect(
          (hydrogen - oxygen).distance,
          closeTo(MoleculeLayout.bondLength, 0.02),
          reason: 'bonded spheres touch: one diameter apart',
        );
      }
      // The two hydrogens sit on opposite sides of the oxygen, so the shape is
      // bent rather than a straight line.
      expect(hydrogens[0].dy, lessThan(oxygen.dy));
      expect(hydrogens[1].dy, greaterThan(oxygen.dy));
      expect(hydrogens[0].dx, closeTo(hydrogens[1].dx, 0.001));
      expect(
        oxygen.dx,
        greaterThan(hydrogens[0].dx),
        reason: 'the hydrogens open away from the oxygen, as in the artwork',
      );
    });

    test(
      '2. CH₄ puts a hydrogen above, below, left and right of the carbon',
      () {
        final layout = MoleculeLayout.of(FormulaParser.parse('CH4'));

        expect(layout.atoms.map((a) => a.symbol), ['C', 'H', 'H', 'H', 'H']);
        expect(layout.bonds, hasLength(4));

        final carbon = layout.atoms[0].center;
        final offsets = layout.atoms
            .skip(1)
            .map((a) => a.center - carbon)
            .toList();
        for (final offset in offsets) {
          expect(offset.distance, closeTo(MoleculeLayout.bondLength, 0.02));
        }
        expect(offsets.any((o) => o.dx == 0 && o.dy < 0), isTrue);
        expect(offsets.any((o) => o.dx == 0 && o.dy > 0), isTrue);
        expect(offsets.any((o) => o.dx < 0 && o.dy == 0), isTrue);
        expect(offsets.any((o) => o.dx > 0 && o.dy == 0), isTrue);
      },
    );

    test('3. CO₂ is a straight O=C=O line with the carbon in the middle', () {
      final layout = MoleculeLayout.of(FormulaParser.parse('CO2'));

      // The formula is written C-first, so the carbon is atom 0.
      expect(layout.atoms.map((a) => a.symbol), ['C', 'O', 'O']);
      expect(layout.bonds, hasLength(2));
      expect(layout.bonds, [
        const MoleculeBond(0, 1),
        const MoleculeBond(0, 2),
      ]);

      final carbon = layout.atoms[0].center;
      expect(layout.atoms[1].center.dx, lessThan(carbon.dx));
      expect(layout.atoms[2].center.dx, greaterThan(carbon.dx));
      for (final atom in layout.atoms.skip(1)) {
        expect(atom.center.dy, closeTo(carbon.dy, 0.001));
        expect(
          (atom.center - carbon).distance,
          closeTo(MoleculeLayout.bondLength, 0.001),
        );
      }
    });

    test('4. Diatomics are two touching spheres with one bond', () {
      for (final formula in ['H2', 'O2', 'N2', 'Cl2']) {
        final layout = MoleculeLayout.of(FormulaParser.parse(formula));
        expect(layout.atoms, hasLength(2), reason: formula);
        expect(layout.bonds, hasLength(1), reason: formula);
        expect(
          (layout.atoms[0].center - layout.atoms[1].center).distance,
          closeTo(MoleculeLayout.bondLength, 0.001),
          reason: formula,
        );
      }
    });

    test('5. Every drawn atom sits inside the bounding box', () {
      const formulas = ['H2O', 'CO2', 'CH4', 'NH3', 'H2O2', 'H2', 'O2'];
      for (final formula in formulas) {
        final layout = MoleculeLayout.of(FormulaParser.parse(formula));
        for (final atom in layout.atoms) {
          expect(
            atom.center.dx,
            inInclusiveRange(0.5, layout.size.width - 0.5),
          );
          expect(
            atom.center.dy,
            inInclusiveRange(0.5, layout.size.height - 0.5),
          );
        }
      }
    });

    test('6. An undrawn formula still lays out without throwing', () {
      // KClO3 has no template, so it falls back to a chain — it must still be
      // drawable and must keep every atom the engine parsed.
      final layout = MoleculeLayout.of(FormulaParser.parse('KClO3'));
      expect(layout.atoms, hasLength(5));
      expect(layout.bonds, hasLength(4));
      expect(layout.atoms.map((a) => a.symbol).toSet(), {'K', 'Cl', 'O'});
    });
  });

  group('MoleculeView widget', () {
    Future<void> pumpMolecule(
      WidgetTester tester,
      Substance substance, {
      Size size = const Size(390, 844),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(child: MoleculeView(substance: substance)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('1. Draws exactly the atoms the engine parsed', (tester) async {
      await pumpMolecule(tester, molecule('H2O'));
      final symbols = drawnSymbols(tester);
      expect(symbols, hasLength(3));
      expect(symbols.where((s) => s == 'H'), hasLength(2));
      expect(symbols.where((s) => s == 'O'), hasLength(1));
    });

    testWidgets('2. A coefficient draws that many separate molecules', (
      tester,
    ) async {
      await pumpMolecule(tester, molecule('H2O', 2));
      final symbols = drawnSymbols(tester);
      expect(symbols, hasLength(6));
      expect(symbols.where((s) => s == 'H'), hasLength(4));
      expect(symbols.where((s) => s == 'O'), hasLength(2));
    });

    testWidgets('3. Subscripts are never altered by the drawing', (
      tester,
    ) async {
      await pumpMolecule(tester, molecule('CH4'));
      final symbols = drawnSymbols(tester);
      expect(symbols, ['C', 'H', 'H', 'H', 'H']);

      await pumpMolecule(tester, molecule('CO2'));
      expect(drawnSymbols(tester), ['C', 'O', 'O']);
    });

    testWidgets('4. Every atom sphere carries its element colour', (
      tester,
    ) async {
      await pumpMolecule(tester, molecule('CO2'));
      final spheres = tester.widgetList<AtomSphere>(find.byType(AtomSphere));
      for (final sphere in spheres) {
        expect(
          elementColor(sphere.symbol),
          isNot(elementColor('X')),
          reason: '${sphere.symbol} must resolve to its own palette colour',
        );
      }
    });

    testWidgets('5. Describes the substance for screen readers', (
      tester,
    ) async {
      await pumpMolecule(tester, molecule('H2O', 2));
      final labels = tester
          .widgetList<Semantics>(find.byType(Semantics))
          .map((node) => node.properties.label)
          .whereType<String>();
      expect(labels, contains('2H2O: 2 molecules, H 4, O 2 atoms'));
    });

    testWidgets('6. Fits a 360x640 phone without overflow', (tester) async {
      await pumpMolecule(tester, molecule('C3H8'), size: const Size(360, 640));
      expect(tester.takeException(), isNull);
    });
  });

  group('Session 5 LEARN molecule stage (PDF pages 13-14)', () {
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

    Future<void> pumpLesson(
      WidgetTester tester, {
      Size size = const Size(390, 844),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final session = SessionCatalog.sessionAt(5);
      final controller = controllerFor(5);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityHost(
                activity: session.activities.first,
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    MoleculeReactionBlock block() {
      final payload =
          SessionCatalog.sessionAt(5).learn.payload as LessonPayload;
      return payload.blocks.whereType<MoleculeReactionBlock>().single;
    }

    /// Atom spheres that belong to a molecule diagram. The element key also
    /// draws spheres, so they have to be excluded from a composition count.
    List<String> stageMoleculeSymbols(WidgetTester tester) => tester
        .widgetList<AtomSphere>(
          find.descendant(
            of: find.byType(MoleculeView),
            matching: find.byType(AtomSphere),
          ),
        )
        .map((sphere) => sphere.symbol)
        .toList();

    /// Scrolls a control into view before tapping it, then settles animations.
    Future<void> tapText(WidgetTester tester, String text) async {
      final target = find.text(text).first;
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pump();
    }

    testWidgets('1. The lesson renders the source reaction diagram', (
      tester,
    ) async {
      await pumpLesson(tester);

      expect(find.byType(MoleculeStageView), findsOneWidget);
      expect(find.text('Reactants'), findsOneWidget);
      expect(find.text('Products'), findsOneWidget);
      expect(find.text('(Methane)'), findsOneWidget);
      expect(find.text('(Oxygen)'), findsOneWidget);
      expect(find.text('(Carbon Dioxide)'), findsOneWidget);
      expect(find.text('(Water)'), findsOneWidget);

      // CH4 (5) + 2 x O2 (4) + CO2 (3) + 2 x H2O (6) = 18 spheres.
      final symbols = stageMoleculeSymbols(tester);
      expect(symbols, hasLength(18));
      expect(symbols.where((s) => s == 'C'), hasLength(2));
      expect(symbols.where((s) => s == 'H'), hasLength(8));
      expect(symbols.where((s) => s == 'O'), hasLength(8));
    });

    testWidgets('2. The element key lists Carbon, Oxygen and Hydrogen', (
      tester,
    ) async {
      await pumpLesson(tester);
      expect(find.text('Carbon (C)'), findsOneWidget);
      expect(find.text('Oxygen (O)'), findsOneWidget);
      expect(find.text('Hydrogen (H)'), findsOneWidget);
    });

    testWidgets('3. Play Animation then Reset drive the documented states', (
      tester,
    ) async {
      await pumpLesson(tester);

      expect(
        find.text('Press Play Animation to turn the reactants into products.'),
        findsOneWidget,
      );

      await tapText(tester, 'Play Animation');
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.textContaining('The old bonds break'),
        findsOneWidget,
        reason: 'the morph has to report that it is running',
      );

      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('The same atoms, rearranged'),
        findsOneWidget,
        reason: 'the reaction has to finish on the products',
      );

      await tapText(tester, 'Reset');
      await tester.pumpAndSettle();
      expect(
        find.text('Press Play Animation to turn the reactants into products.'),
        findsOneWidget,
        reason: 'Reset restores the initial state',
      );
    });

    testWidgets('4. Before the animation the products are held back', (
      tester,
    ) async {
      await pumpLesson(tester);

      List<double> opacities() => tester
          .widgetList<AnimatedOpacity>(
            find.descendant(
              of: find.byType(MoleculeStageView),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .map((w) => w.opacity)
          .toList();

      double brightest(List<double> values) =>
          values.reduce((a, b) => a > b ? a : b);
      double dimmest(List<double> values) =>
          values.reduce((a, b) => a < b ? a : b);

      final before = opacities();
      expect(before, hasLength(2));
      expect(brightest(before), 1.0, reason: 'the reactants start fully lit');
      expect(dimmest(before), lessThan(1), reason: 'the products start dimmed');

      await tapText(tester, 'Play Animation');
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();

      final after = opacities();
      expect(after, hasLength(2));
      expect(
        after.first,
        lessThan(before.first),
        reason: 'the reactants settle back once the products are formed',
      );
      expect(
        after.last,
        greaterThan(before.last),
        reason: 'the products come forward',
      );
      expect(brightest(after), 1.0, reason: 'the products end fully lit');
    });

    testWidgets('5. The drawn reaction is atom-conserving and balanced', (
      tester,
    ) async {
      await pumpLesson(tester);
      final equation = block().equation;

      final validation = EquationValidator.validate(equation);
      expect(validation.isBalanced, isTrue);
      expect(validation.comparisons, hasLength(3));

      // The animation is presentation only: the formulas on screen are the
      // engine's, untouched.
      final symbols = stageMoleculeSymbols(tester);
      expect(symbols, hasLength(18));
      expect(symbols.where((s) => s == 'C'), hasLength(2));
      expect(symbols.where((s) => s == 'H'), hasLength(8));
      expect(symbols.where((s) => s == 'O'), hasLength(8));
    });

    testWidgets('6. Renders without overflow at every target viewport', (
      tester,
    ) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpLesson(tester, size: size);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Session 5 LEARN must fit $size',
        );
      }
    });
  });

  group('MoleculeReactionBlock authoring', () {
    test('1. Rejects a name list that does not match the substances', () {
      expect(
        () => MoleculeReactionBlock(
          (SessionCatalog.sessionAt(5).learn.payload as LessonPayload).blocks
              .whereType<MoleculeReactionBlock>()
              .single
              .equation,
          names: const ['Only one'],
        ),
        throwsArgumentError,
      );
    });

    test('2. Session 5 LEARN keeps the source cluster labels', () {
      final payload =
          SessionCatalog.sessionAt(5).learn.payload as LessonPayload;
      final block = payload.blocks.whereType<MoleculeReactionBlock>().single;
      expect(block.names, const [
        'Methane',
        'Oxygen',
        'Carbon Dioxide',
        'Water',
      ]);
      expect(
        block.equation.toString(),
        'CH4 + 2O2 → CO2 + 2H2O',
        reason: 'PDF p. 13 prints CH₄ + 2O₂ → CO₂ + 2H₂O',
      );
    });
  });
}
