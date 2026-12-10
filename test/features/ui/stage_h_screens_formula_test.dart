import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/balance_game/balance_game_screen.dart';
import 'package:atomix/features/learn/learn_screen.dart';
import 'package:atomix/features/mini_games/screens/coefficient_challenge_screen.dart';
import 'package:atomix/features/mini_games/screens/count_atoms_screen.dart';
import 'package:atomix/features/mini_games/screens/fix_equation_screen.dart';
import 'package:atomix/features/mini_games/screens/reaction_match_screen.dart';
import 'package:atomix/features/periodic_table/periodic_table_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/progress/progress_screen.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/sessions/utils/chemistry_text.dart';

const viewports = <Size>[Size(360, 800), Size(390, 844), Size(412, 915)];

void main() {
  group('Phase 7 — feature screens lay out at every portrait size', () {
    final screens = <String, Widget Function()>{
      'Learn': () => const LearnScreen(),
      'Practice': () => const PracticeScreen(),
      'Balance Game': () => const BalanceGameScreen(),
      'Quiz': () => const QuizScreen(),
      'Periodic Table': () => const PeriodicTableScreen(),
      'Progress': () => const ProgressScreen(),
      'Count the Atoms': () => const CountAtomsScreen(),
      'Coefficient Challenge': () => const CoefficientChallengeScreen(),
      'Reaction Match': () => const ReactionMatchScreen(),
      'Fix the Equation': () => const FixEquationScreen(),
    };

    for (final entry in screens.entries) {
      for (final size in viewports) {
        testWidgets('${entry.key} at ${size.width.toInt()}px', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(MaterialApp(home: entry.value()));
          // Bounded frames: several of these screens animate continuously.
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }

          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} at $size',
          );
        });
      }
    }
  });

  group('Phase 5 — every PDF formula renders with real subscripts', () {
    // These are the formulas the source prints; the renderer must keep the
    // leading coefficient at full size and shrink only the subscript.
    const formulas = <String, String>{
      'H2': 'H₂',
      'O2': 'O₂',
      'H2O': 'H₂O',
      'CO2': 'CO₂',
      'CH4': 'CH₄',
      'Al2O3': 'Al₂O₃',
      'C6H12O6': 'C₆H₁₂O₆',
      'KClO3': 'KClO₃',
      'NaCl': 'NaCl',
      'Fe2O3': 'Fe₂O₃',
    };

    test('1. Each printed formula has a distinct subscript rendering', () {
      formulas.forEach((plain, pretty) {
        expect(prettyFormula(plain), pretty, reason: plain);
      });
    });

    test('2. Coefficients stay full size and only subscripts shrink', () {
      expect(prettyFormula('2H2O'), '2H₂O');
      expect(prettyFormula('4Fe2O3'), '4Fe₂O₃');
      expect(
        prettyFormula('CH4 + 2O2 -> CO2 + 2H2O'),
        'CH₄ + 2O₂ -> CO₂ + 2H₂O',
      );
    });

    test('3. No rendered formula still contains a bare digit subscript', () {
      for (final plain in formulas.keys) {
        final pretty = prettyFormula(plain);
        expect(
          pretty,
          isNot(matches(RegExp(r'[A-Za-z]\d'))),
          reason: '$plain leaked an unsubscripted digit into $pretty',
        );
      }
    });

    test('4. Formulas that are already pretty pass through unchanged', () {
      for (final pretty in formulas.values) {
        expect(prettyFormula(pretty), pretty);
      }
    });
  });
}
