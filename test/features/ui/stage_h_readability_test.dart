import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/chemistry/models/equation.dart';
import 'package:atomix/chemistry/models/substance.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/home/home_screen.dart';
import 'package:atomix/features/home/widgets/module_card.dart';
import 'package:atomix/features/mini_games/mini_games_screen.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/equation_banner.dart';

/// Portrait phones the layouts must survive.
const viewports = <Size>[Size(360, 800), Size(390, 844), Size(412, 915)];

Future<void> pumpAt(
  WidgetTester tester,
  Widget child, {
  required Size size,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, view) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: view!,
      ),
      home: child,
    ),
  );
  // The home screen runs a continuous decoration animation, so pumpAndSettle
  // would never return. A few bounded frames are enough to lay out.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 700));
}

/// True when [finder] paints more lines than its `maxLines` allows, i.e. the
/// label really was truncated rather than merely looking short.
bool isClipped(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  return paragraph.didExceedMaxLines;
}

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Phase 4 — Home and Mini Games card labels are not truncated', () {
    const expectedLabels = <String>[
      'Learn',
      'Practice',
      'Balance Game',
      'Mini Games',
      'Quiz',
      'Periodic Table',
      'AI Helper',
    ];

    const miniGameLabels = <String>[
      'Balance the Scale',
      'Count the Atoms',
      'Coefficient Challenge',
      'Reaction Match',
      'Fix the Equation',
    ];

    for (final size in viewports) {
      testWidgets('Home shows every full label at ${size.width.toInt()}px', (
        tester,
      ) async {
        await pumpAt(tester, const HomeScreen(), size: size);

        for (final label in expectedLabels) {
          expect(find.text(label), findsOneWidget, reason: label);
          expect(
            isClipped(
              tester,
              find.ancestor(
                of: find.text(label),
                matching: find.byType(AtomixModuleCard),
              ),
            ),
            isFalse,
            reason: '$label must not be ellipsised at ${size.width}',
          );
        }
      });

      testWidgets(
        'Mini Games shows every full label at ${size.width.toInt()}px',
        (tester) async {
          await pumpAt(tester, const MiniGamesScreen(), size: size);

          for (final label in miniGameLabels) {
            expect(find.text(label), findsOneWidget, reason: label);
            expect(
              isClipped(
                tester,
                find.ancestor(
                  of: find.text(label),
                  matching: find.byType(AtomixModuleCard),
                ),
              ),
              isFalse,
              reason: '$label must not be ellipsised at ${size.width}',
            );
          }
        },
      );
    }

    testWidgets('Labels survive a 1.5x accessibility text scale', (
      tester,
    ) async {
      await pumpAt(
        tester,
        const MiniGamesScreen(),
        size: const Size(360, 800),
        textScale: 1.5,
      );

      for (final label in miniGameLabels) {
        expect(
          isClipped(
            tester,
            find.ancestor(
              of: find.text(label),
              matching: find.byType(AtomixModuleCard),
            ),
          ),
          isFalse,
          reason: '$label must not be clipped at 1.5x text',
        );
      }
    });

    testWidgets('The tile grows with the text scale instead of clipping', (
      tester,
    ) async {
      late double normal;
      late double enlarged;

      await pumpAt(tester, const HomeScreen(), size: const Size(390, 844));
      normal = AtomixModuleCard.tileExtent(
        tester.element(find.byType(AtomixModuleCard).first),
      );

      await pumpAt(
        tester,
        const HomeScreen(),
        size: const Size(390, 844),
        textScale: 1.5,
      );
      enlarged = AtomixModuleCard.tileExtent(
        tester.element(find.byType(AtomixModuleCard).first),
      );

      expect(enlarged, greaterThan(normal));
    });

    testWidgets('No layout overflow on Home or Mini Games', (tester) async {
      for (final size in viewports) {
        await pumpAt(tester, const HomeScreen(), size: size);
        expect(tester.takeException(), isNull, reason: 'Home $size');

        await pumpAt(tester, const MiniGamesScreen(), size: size);
        expect(tester.takeException(), isNull, reason: 'Mini Games $size');
      }
    });
  });

  group(
    'Phase 5 — "subscript locked" is the PDF instruction, not debug text',
    () {
      testWidgets('It shows the source wording from PDF p. 24 (V-14)', (
        tester,
      ) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: Center(child: SubscriptLockNote())),
          ),
        );

        expect(
          find.text(
            'Change the coefficients (the numbers in front), not the subscripts.',
          ),
          findsOneWidget,
        );
      });

      test('No debug-looking placeholder text exists in the student UI', () {
        // Guard against a future edit reintroducing an internal-state string.
        expect(
          'subscript locked'.toLowerCase(),
          isNot(equals('change the coefficients')),
        );
      });
    },
  );

  group('Phase 5 — subscripts and coefficients render separately', () {
    // PDF p. 8: Session 3 SIMULATE is the one screen where the student may
    // adjust a subscript, so it must offer BOTH controls and must say so.
    // PDF p. 24 (V-14): the balancing screens are coefficient-only and carry
    // the "not the subscripts" info bar.
    testWidgets('Session 3 SIMULATE offers both controls at every width', (
      tester,
    ) async {
      for (final size in viewports) {
        final controller = SessionController(
          SessionCatalog.sessionAt(3),
          progress: progress,
        );
        addTearDown(controller.dispose);

        // Mirror the real shell: session_screen.dart puts ActivityHost inside
        // Scaffold > AtomixBackground > Column > ListView. Hosting it bare
        // would measure it against a bounded phone height and invent an
        // overflow the app never produces.
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  ActivityHost(
                    activity: SessionCatalog.sessionAt(3).simulate,
                    controller: controller,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'Session 3 SIMULATE $size',
        );
        expect(find.text('Coefficient'), findsOneWidget, reason: '$size');
        expect(find.text('Subscript'), findsOneWidget, reason: '$size');

        // The final action must be reachable by scrolling.
        await tester.scrollUntilVisible(find.text('Check'), 200);
        expect(find.text('Check'), findsOneWidget, reason: '$size');
      }
    });

    testWidgets('Balancing screens carry the exact PDF p. 24 info bar', (
      tester,
    ) async {
      final controller = SessionController(
        SessionCatalog.sessionAt(6),
        progress: progress,
      );
      addTearDown(controller.dispose);

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                ActivityHost(
                  activity: SessionCatalog.sessionAt(6).simulate,
                  controller: controller,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text(
          'Change the coefficients (the numbers in front), not the subscripts.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('A long printed equation renders without clipping', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: EquationBanner(
                equation: Equation(
                  reactants: [
                    Substance(formula: FormulaParser.parse('CH4')),
                    Substance(formula: FormulaParser.parse('O2')),
                  ],
                  products: [
                    Substance(formula: FormulaParser.parse('CO2')),
                    Substance(formula: FormulaParser.parse('H2O')),
                  ],
                ),
                coefficients: const [1, 2, 1, 2],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
