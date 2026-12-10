import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/splash/splash_screen.dart';
import 'package:atomix/features/home/home_screen.dart';
import 'package:atomix/features/learn/learn_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/balance_game/balance_game_screen.dart';
import 'package:atomix/features/mini_games/mini_games_screen.dart';
import 'package:atomix/features/mini_games/screens/count_atoms_screen.dart';
import 'package:atomix/features/mini_games/screens/coefficient_challenge_screen.dart';
import 'package:atomix/features/mini_games/screens/reaction_match_screen.dart';
import 'package:atomix/features/mini_games/screens/fix_equation_screen.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/helper/helper_screen.dart';
import 'package:atomix/features/progress/progress_screen.dart';
import 'stage_i_test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadStageIFonts();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalProgressStorage();
    final repo = ProgressRepository(storage);
    ProgressController.instance.init(repo);
  });

  testWidgets('Capture 00 Splash Screen', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final key = GlobalKey();
    await tester.pumpWidget(
      wrapWithStageIApp(child: const SplashScreen(), boundaryKey: key),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    await captureWidgetScreenshot(
      tester,
      key,
      'feature_00_splash.png',
      pixelRatio: 1.0,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('Capture 01 Home Screen', (tester) async {
    await renderAndCapture(
      tester,
      const HomeScreen(),
      'feature_01_home.png',
      pumpDelay: const Duration(milliseconds: 400),
      settleDelay: const Duration(milliseconds: 600),
    );
  });

  testWidgets('Capture 02 Learn Catalog', (tester) async {
    await renderAndCapture(
      tester,
      const LearnScreen(),
      'feature_02_learn_catalog.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 03 Practice Screen', (tester) async {
    await renderAndCapture(
      tester,
      const PracticeScreen(),
      'feature_03_practice.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 04 Balance Game Screen', (tester) async {
    await renderAndCapture(
      tester,
      const BalanceGameScreen(),
      'feature_04_balance_game.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 05 Mini Games Hub', (tester) async {
    await renderAndCapture(
      tester,
      const MiniGamesScreen(),
      'feature_05_mini_games_hub.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 06 Mini Game Count Atoms', (tester) async {
    await renderAndCapture(
      tester,
      const CountAtomsScreen(),
      'feature_06_mini_count_atoms.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 07 Mini Game Coefficient Challenge', (tester) async {
    await renderAndCapture(
      tester,
      const CoefficientChallengeScreen(),
      'feature_07_mini_coefficient_challenge.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 08 Mini Game Reaction Match', (tester) async {
    await renderAndCapture(
      tester,
      const ReactionMatchScreen(),
      'feature_08_mini_reaction_match.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 09 Mini Game Fix Equation', (tester) async {
    await renderAndCapture(
      tester,
      const FixEquationScreen(),
      'feature_09_mini_fix_equation.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 10 Quiz Screen', (tester) async {
    await renderAndCapture(
      tester,
      const QuizScreen(),
      'feature_10_quiz.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 11 Periodic Table Screen', (tester) async {
    await renderAndCapture(
      tester,
      const PeriodicTableScreen(),
      'feature_11_periodic_table.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 12 AI Helper Screen', (tester) async {
    await renderAndCapture(
      tester,
      const HelperScreen(),
      'feature_12_ai_helper.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });

  testWidgets('Capture 13 Progress Screen', (tester) async {
    await renderAndCapture(
      tester,
      const ProgressScreen(),
      'feature_13_progress.png',
      pumpDelay: const Duration(milliseconds: 100),
      settleDelay: const Duration(milliseconds: 200),
    );
  });
}
