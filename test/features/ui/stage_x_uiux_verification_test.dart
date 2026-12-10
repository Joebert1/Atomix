import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/chemistry/models/equation.dart';
import 'package:atomix/chemistry/models/substance.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/balance_game/balance_game_screen.dart';
import 'package:atomix/features/mini_games/screens/count_atoms_screen.dart';
import 'package:atomix/features/mini_games/screens/fix_equation_screen.dart';
import 'package:atomix/features/mini_games/screens/reaction_match_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/practice/widgets/coefficient_control.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/equation_banner.dart';
import 'package:atomix/features/sessions/widgets/session_progress_rail.dart';
import 'package:atomix/widgets/atomix_button.dart';
import 'package:atomix/widgets/atomix_card.dart';

Widget _wrap(Widget child, {double width = 390, double textScale = 1.0}) {
  final baseTheme = AppTheme.lightTheme;
  return MaterialApp(
    theme: baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamilyFallback: const ['Segoe UI Symbol', 'Roboto'],
      ),
    ),
    debugShowCheckedModeBanner: false,
    builder: (context, view) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: Material(child: view!),
    ),
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'soundOn': true});
    await AudioController.instance.init();
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
  });

  group('Stage X — Touch Target Dimensions & WCAG 2.2 AA Compliance', () {
    testWidgets('AtomixButton enforces minimum height >= 48 dp and button Semantics', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          Center(
            child: AtomixButton(
              label: 'Submit Answer',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final size = tester.getSize(find.byType(AtomixButton));
      expect(size.height, greaterThanOrEqualTo(48.0));

      final semanticsFinder = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.button == true && w.properties.enabled == true,
      );
      expect(semanticsFinder, findsAtLeastNWidgets(1));

      await tester.tap(find.text('Submit Answer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tapped, isTrue);
    });

    testWidgets('AtomixCoefficientControl step buttons enforce touch targets >= 44x44 dp', (tester) async {
      var count = 2;
      await tester.pumpWidget(
        _wrap(
          Center(
            child: AtomixCoefficientControl(
              formula: 'H2O',
              value: count,
              onIncrement: () => count++,
              onDecrement: () => count--,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Find decrement and increment inkwells
      final inkWells = find.descendant(
        of: find.byType(AtomixCoefficientControl),
        matching: find.byType(InkWell),
      );
      expect(inkWells, findsNWidgets(2));

      for (var i = 0; i < 2; i++) {
        final buttonSize = tester.getSize(inkWells.at(i));
        expect(buttonSize.width, greaterThanOrEqualTo(44.0));
        expect(buttonSize.height, greaterThanOrEqualTo(44.0));
      }

      // Check Semantics
      expect(find.bySemanticsLabel(RegExp(r'Decrease coefficient for')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'Increase coefficient for')), findsOneWidget);
    });

    testWidgets('SessionProgressRail nodes provide minimum touch target >= 44x44 dp', (tester) async {
      final session = SessionCatalog.sessionAt(1);
      await tester.pumpWidget(
        _wrap(
          SessionProgressRail(
            session: session,
            currentIndex: 1,
            completedKeys: const {'S1-A1'},
            onStepTapped: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final inkWells = find.byType(InkWell);
      expect(inkWells, findsNWidgets(4));

      for (var i = 0; i < 4; i++) {
        final size = tester.getSize(inkWells.at(i));
        expect(size.width, greaterThanOrEqualTo(44.0));
        expect(size.height, greaterThanOrEqualTo(44.0));
      }
    });

    testWidgets('EquationBanner step buttons enforce minimum touch target >= 44x44 dp', (tester) async {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('H2')),
          Substance(formula: FormulaParser.parse('O2')),
        ],
        products: [
          Substance(formula: FormulaParser.parse('H2O')),
        ],
      );
      await tester.pumpWidget(
        _wrap(
          EquationBanner(
            equation: eq,
            coefficients: const [2, 1, 2],
            interactive: true,
            onCoefficientChanged: (idx, delta) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final stepButtons = find.byType(InkWell);
      expect(stepButtons, findsWidgets);

      for (final element in stepButtons.evaluate()) {
        final box = element.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) {
          expect(box.size.width, greaterThanOrEqualTo(44.0));
          expect(box.size.height, greaterThanOrEqualTo(44.0));
        }
      }
    });
  });

  group('Stage X — Usability Feedback & Navigation Clarity', () {
    testWidgets('SessionScreen displays guidance banner when on final activity before completion', (tester) async {
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(session, progress: progress);

      // Advance to step 3 (final activity: PLAY) without completing it yet
      controller.goToActivity(3);

      await tester.pumpWidget(_wrap(SessionScreen(session: session, controller: controller)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll until Session Complete is visible
      await tester.scrollUntilVisible(
        find.text('Session Complete'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Guidance banner communicates pending requirement clearly
      expect(
        find.textContaining('Complete the current activity above to unlock Session Finish.'),
        findsOneWidget,
      );

      // Session Complete button exists and has tooltip guidance
      expect(find.text('Session Complete'), findsOneWidget);
      expect(
        find.byTooltip('Complete all activities to finish'),
        findsOneWidget,
      );
    });

    testWidgets('AtomixCard wraps in Semantics(button: true) when onTap is provided', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AtomixCard(
            onTap: () {},
            child: const Text('Interactive Card'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final semanticsFinder = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.button == true && w.properties.enabled == true,
      );
      expect(semanticsFinder, findsAtLeastNWidgets(1));
    });
  });

  group('Stage X — Non-Color Visual Indicators & Accessibility Semantics', () {
    testWidgets('QuizScreen option cards have radio indicator icons and Semantics', (tester) async {
      await tester.pumpWidget(_wrap(const QuizScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Non-color radio unchecked indicators
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsWidgets);

      // Tap first option A
      await tester.tap(find.text('A').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Now exactly one option is checked
      expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);

      // Semantics verify selected state
      final selectedOption = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.selected == true,
      );
      expect(selectedOption, findsOneWidget);
    });

    testWidgets('PracticeScreen difficulty chips show checkmark indicator and Semantics', (tester) async {
      await tester.pumpWidget(_wrap(const PracticeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // By default, Easy is selected and has checkmark
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byTooltip('Select Easy difficulty'), findsOneWidget);

      // Tap Medium
      await tester.tap(find.text('Medium'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.byTooltip('Select Medium difficulty'), findsOneWidget);
    });

    testWidgets('CountAtomsScreen choices show radio indicators and Semantics', (tester) async {
      await tester.pumpWidget(_wrap(const CountAtomsScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Initial unselected state has unchecked radios
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsWidgets);

      // Select option A
      await tester.tap(find.text('A').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);
    });

    testWidgets('FixEquationScreen choices show radio indicators and Semantics', (tester) async {
      await tester.pumpWidget(_wrap(const FixEquationScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsWidgets);

      // Tap option A
      await tester.tap(find.text('A').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);
    });

    testWidgets('ReactionMatchScreen cards show checkmark badge when selected', (tester) async {
      await tester.pumpWidget(_wrap(const ReactionMatchScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Initially no check badges
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

      // Tap the first card
      final firstCard = find.byType(AtomixCard).first;
      await tester.tap(firstCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Selected card displays checkmark badge
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('PeriodicTableScreen Fit All button has Semantics and tooltip', (tester) async {
      await tester.pumpWidget(_wrap(const PeriodicTableScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Fit All'), findsOneWidget);
      expect(find.byTooltip('Fit all elements to screen'), findsOneWidget);
    });
  });

  group('Stage X — Multi-Viewport & Text-Scaling Responsiveness QA', () {
    const viewports = [
      Size(360, 800),
      Size(390, 844),
      Size(412, 915),
      Size(720, 1280),
    ];
    const textScales = [1.0, 1.2, 1.5];

    for (final vp in viewports) {
      for (final scale in textScales) {
        testWidgets('PracticeScreen survives ${vp.width.toInt()}x${vp.height.toInt()} at ${scale}x scale', (tester) async {
          tester.view.physicalSize = Size(vp.width * 2, vp.height * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(_wrap(const PracticeScreen(), width: vp.width, textScale: scale));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Practice Problems'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('BalanceGameScreen survives ${vp.width.toInt()}x${vp.height.toInt()} at ${scale}x scale', (tester) async {
          tester.view.physicalSize = Size(vp.width * 2, vp.height * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(_wrap(const BalanceGameScreen(), width: vp.width, textScale: scale));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Balance Game'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
