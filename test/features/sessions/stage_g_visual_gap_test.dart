import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/screens/activities/molecule_atom_counter.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/molecule_balance_scale.dart';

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

  group('Session 7 LEARN (PDF p. 34, V-31)', () {
    List<ReferenceRow> rows() {
      final payload =
          SessionCatalog.sessionAt(7).learn.payload as LessonPayload;
      return payload.blocks.whereType<ReferenceTableBlock>().single.rows;
    }

    test('1. The five-row examples table is present', () {
      expect(rows(), hasLength(5));
    });

    test('2. Every printed unbalanced/balanced pair is transcribed', () {
      expect(rows().map((r) => r.left.split('\n').first), [
        'H₂ + O₂ → H₂O',
        'H₂ + Cl₂ → HCl',
        'N₂ + H₂ → NH₃',
        'Fe + O₂ → Fe₂O₃',
        'CH₄ + O₂ → CO₂ + H₂O',
      ]);
      expect(rows().map((r) => r.right.split('\n').first), [
        '2H₂ + O₂ → 2H₂O',
        'H₂ + Cl₂ → 2HCl',
        'N₂ + 3H₂ → 2NH₃',
        '4Fe + 3O₂ → 2Fe₂O₃',
        'CH₄ + 2O₂ → CO₂ + 2H₂O',
      ]);
    });

    test('3. Each row prints per-element counts for both sides', () {
      for (final row in rows()) {
        for (final cell in [row.left, row.right]) {
          final counts = cell.split('\n').last;
          expect(counts, contains('|'), reason: cell);
          expect(RegExp(r'\w+: \d+').allMatches(counts), isNotEmpty);
        }
      }
    });

    test('4. Row 5 reports the true oxygen count, not the source typo', () {
      // The source prints "O: 1" for CO2 + H2O, which holds three oxygens.
      final row5 = rows().last;

      expect(row5.left, contains('O: 3'));
      expect(row5.left, isNot(contains('O: 1')));
    });

    test('5. The table sits between the scale and the balanced callouts', () {
      final blocks =
          (SessionCatalog.sessionAt(7).learn.payload as LessonPayload).blocks;

      final table = blocks.indexWhere((b) => b is ReferenceTableBlock);
      final scale = blocks.indexWhere((b) => b is BalanceScaleStageBlock);
      final callout = blocks.indexWhere(
        (b) => b is CalloutBlock && b.title == 'Balanced',
      );

      expect(scale, isNonNegative);
      expect(table, greaterThan(scale));
      expect(callout, greaterThan(table));
    });
  });

  group('Session 7 EXPLORE (PDF p. 35, V-34)', () {
    testWidgets('1. Quick Guide, both side panels and the footer all render', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        ActivityHost(
          activity: SessionCatalog.sessionAt(7).explore,
          controller: controller,
        ),
      );

      expect(find.text('Quick Guide'), findsOneWidget);
      expect(find.text('Reactants'), findsWidgets);
      expect(find.text('Products'), findsWidgets);
      expect(find.textContaining('Atoms on both sides'), findsOneWidget);
    });

    testWidgets('2. The footer reports the engine truth, not the source typo', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        MoleculeAtomCounter(
          equation:
              SessionCatalog.sessionAt(7).explore.payload is ClassifyPayload
              ? (SessionCatalog.sessionAt(7).explore.payload as ClassifyPayload)
                    .balanceItems
                    .first
                    .equation
              : throw StateError('expected ClassifyPayload'),
        ),
      );

      // H2 + O2 -> H2O: oxygen is 2 on the left and 1 on the right.
      // The source prints "1 = 1"; the app must not repeat that.
      expect(find.text('2 = 1'), findsOneWidget);
      expect(find.text('1 = 1'), findsNothing);
    });
  });

  group('Session 7 SIMULATE (PDF pp. 36-37, V-35 / V-36)', () {
    testWidgets('1. Pans are labelled and carry molecule clusters', (
      tester,
    ) async {
      final controller = controllerFor(7);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        ActivityHost(
          activity: SessionCatalog.sessionAt(7).simulate,
          controller: controller,
        ),
      );

      expect(find.byType(MoleculeBalanceScale), findsOneWidget);
      expect(find.text('Reactants'), findsWidgets);
      expect(find.text('Products'), findsWidgets);
    });
  });
  group('Session 5 SIMULATE (PDF p. 15, V-05)', () {
    testWidgets('1. Tray, drop zones and per-slot atom counts are present', (
      tester,
    ) async {
      final controller = controllerFor(5);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        ActivityHost(
          activity: SessionCatalog.sessionAt(5).simulate,
          controller: controller,
        ),
      );

      expect(find.text('Available Molecules'), findsOneWidget);
      expect(find.text('Reactant 1'), findsOneWidget);
      expect(find.text('Reactant 2'), findsOneWidget);
      expect(find.text('Product'), findsOneWidget);
      expect(find.text('Atom Count'), findsNWidgets(3));
      expect(find.text('Drop here'), findsNWidgets(3));
    });

    testWidgets('2. The header reports real progress, not the source 1/5', (
      tester,
    ) async {
      final controller = controllerFor(5);
      addTearDown(controller.dispose);
      await pumpView(
        tester,
        ActivityHost(
          activity: SessionCatalog.sessionAt(5).simulate,
          controller: controller,
        ),
      );

      // PDF page 15 draws "1/5"; the app has the three printed equations of
      // page 15, so it reports the truthful denominator.
      expect(find.textContaining('Reaction 1 of 3'), findsOneWidget);
      expect(find.textContaining('1/5'), findsNothing);
    });

    testWidgets('3. Only Session 5 opts into the tray', (tester) async {
      expect(
        (SessionCatalog.sessionAt(5).simulate.payload as RearrangePayload)
            .showMoleculeTray,
        isTrue,
      );
      expect(
        (SessionCatalog.sessionAt(4).simulate.payload as RearrangePayload)
            .showMoleculeTray,
        isFalse,
      );
    });
  });
}
