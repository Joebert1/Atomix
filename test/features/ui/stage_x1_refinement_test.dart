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
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/widgets/equation_banner.dart';
import 'package:atomix/features/sessions/widgets/session_progress_rail.dart';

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
  late List<SfxType> playedSfx;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'soundOn': true});
    playedSfx = [];
    AudioController.instance.onSfxPlayedForTest = (type) => playedSfx.add(type);
    await AudioController.instance.init();
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
  });

  tearDown(() {
    AudioController.instance.onSfxPlayedForTest = null;
  });

  group('Stage X.1 — Task 1: Difficulty Chip Readability & Dimensions', () {
    testWidgets('PracticeScreen chips enforce minimum height >= 44 dp and remain readable at 1.0x, 1.2x, 1.5x', (tester) async {
      for (final scale in [1.0, 1.2, 1.5]) {
        await tester.pumpWidget(_wrap(const PracticeScreen(), width: 360, textScale: scale));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Easy'), findsOneWidget);
        expect(find.text('Medium'), findsOneWidget);
        expect(find.text('Hard'), findsOneWidget);

        // Verify chips meet minimum touch target height
        final chips = find.byTooltip('Select Easy difficulty');
        expect(chips, findsOneWidget);
        final chipSize = tester.getSize(chips);
        expect(chipSize.height, greaterThanOrEqualTo(44.0));
      }
    });

    testWidgets('BalanceGameScreen chips enforce minimum height >= 44 dp and adapt layout at 1.0x, 1.2x, 1.5x', (tester) async {
      for (final scale in [1.0, 1.2, 1.5]) {
        await tester.pumpWidget(_wrap(const BalanceGameScreen(), width: 360, textScale: scale));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Easy'), findsOneWidget);
        expect(find.text('Medium'), findsOneWidget);
        expect(find.text('Hard'), findsOneWidget);
        expect(find.text('Expert'), findsOneWidget);

        // Verify chip meets minimum touch target height
        final easyChip = find.byTooltip('Select Easy difficulty');
        expect(easyChip, findsOneWidget);
        final chipSize = tester.getSize(easyChip);
        expect(chipSize.height, greaterThanOrEqualTo(44.0));
      }
    });
  });

  group('Stage X.1 — Task 2: EquationBanner Stepper Touch Targets (>= 44x44 dp)', () {
    testWidgets('EquationBanner steppers provide at least 44x44 dp hit area for both buttons', (tester) async {
      final changes = <int>[];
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
            coefficients: const [1, 1, 1],
            interactive: true,
            minCoefficient: 1,
            maxCoefficient: 12,
            onCoefficientChanged: (idx, delta) => changes.add(delta),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final stepButtons = find.descendant(
        of: find.byType(CoefficientStepper),
        matching: find.byType(InkWell),
      );
      // 3 steppers * 2 buttons each = 6 buttons
      expect(stepButtons, findsNWidgets(6));

      for (var i = 0; i < 6; i++) {
        final size = tester.getSize(stepButtons.at(i));
        expect(size.width, greaterThanOrEqualTo(44.0));
        expect(size.height, greaterThanOrEqualTo(44.0));
      }

      // First stepper increase button
      final increaseFirst = stepButtons.first;
      await tester.tap(increaseFirst);
      await tester.pump();
      expect(changes, equals([1]));

      // Check disabled state on decrease button at minimum value 1
      final decreaseFirst = stepButtons.at(1);
      final inkWell = tester.widget<InkWell>(decreaseFirst);
      expect(inkWell.onTap, isNull);
      await tester.tap(decreaseFirst);
      await tester.pump();
      expect(changes, equals([1])); // Unchanged, tapping disabled button had no effect
    });
  });

  group('Stage X.1 — Task 3: Audio Feedback Audit (No Duplicates & Channel Separation)', () {
    testWidgets('QuizScreen card selection triggers exactly 1 sound effect (cardTap), 0 duplicates', (tester) async {
      await tester.pumpWidget(_wrap(const QuizScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      playedSfx.clear();
      // Select option A
      await tester.tap(find.text('A').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Must be exactly one sound event, cardTap
      expect(playedSfx, equals([SfxType.cardTap]));
    });

    testWidgets('CountAtomsScreen card selection triggers exactly 1 sound effect (cardTap)', (tester) async {
      await tester.pumpWidget(_wrap(const CountAtomsScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      playedSfx.clear();
      await tester.tap(find.text('A').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(playedSfx, equals([SfxType.cardTap]));
    });

    testWidgets('FixEquationScreen card selection triggers exactly 1 sound effect (cardTap)', (tester) async {
      await tester.pumpWidget(_wrap(const FixEquationScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      playedSfx.clear();
      await tester.tap(find.text('A').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(playedSfx, equals([SfxType.cardTap]));
    });

    testWidgets('ReactionMatchScreen card selection triggers exactly 1 sound effect (cardTap)', (tester) async {
      await tester.pumpWidget(_wrap(const ReactionMatchScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      playedSfx.clear();
      final firstCard = find.byType(InkWell).first;
      await tester.tap(firstCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(playedSfx, equals([SfxType.cardTap]));
    });

    testWidgets('Navigation audio on progress rail remains distinct (navigation type)', (tester) async {
      final session = SessionCatalog.sessionAt(1);
      await tester.pumpWidget(
        _wrap(
          SessionProgressRail(
            session: session,
            currentIndex: 0,
            completedKeys: const {'S1-A1'},
            onStepTapped: (_) {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      playedSfx.clear();
      final secondNode = find.byType(InkWell).at(1);
      await tester.tap(secondNode);
      await tester.pump();

      expect(playedSfx, equals([SfxType.navigation]));
    });

    testWidgets('Disabling SFX preference blocks all sound effects', (tester) async {
      AudioController.instance.setSound(false);
      playedSfx.clear();

      await AudioController.instance.playSfx(SfxType.buttonTap);
      await AudioController.instance.playSfx(SfxType.cardTap);
      await AudioController.instance.playSfx(SfxType.navigation);

      expect(playedSfx, isEmpty);
    });
  });
}
