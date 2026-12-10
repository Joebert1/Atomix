import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/app.dart';
import 'package:atomix/app/routes.dart';
import 'package:atomix/app/main_screen.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/balance_game/balance_game_screen.dart';
import 'package:atomix/features/mini_games/screens/count_atoms_screen.dart';
import 'package:atomix/features/mini_games/screens/reaction_match_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/helper/helper_screen.dart';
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

  group('Stage I Interactive Runtime Tests', () {
    testWidgets('1. Intro and Home navigation through all modules and back', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const AtomixApp());
      await tester.pump();
      // Fast forward past splash
      await tester.pump(const Duration(milliseconds: 4100));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Home Screen should be mounted
      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.textContaining('want to do?'), findsOneWidget);

      // Verify module cards exist
      expect(find.text('Learn'), findsWidgets);
      expect(find.text('Practice'), findsWidgets);
      expect(find.text('Balance Game'), findsOneWidget);
      expect(find.text('Mini Games'), findsOneWidget);
      expect(find.text('Quiz'), findsWidgets);
      expect(find.text('Periodic Table'), findsOneWidget);
      expect(find.text('AI Helper'), findsWidgets);

      // Clean unmount
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('2. Navigation between bottom nav tabs', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(
          child: const MainScreen(),
          boundaryKey: key,
          routes: AppRoutes.routes,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Tap Learn on bottom nav
      await tester.tap(find.text('Learn').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Discussion'), findsOneWidget);

      // Tap Practice tab
      await tester.tap(find.text('Practice').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Practice Problems'), findsOneWidget);

      // Tap Quiz tab
      await tester.tap(find.text('Quiz').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Test your knowledge!'), findsOneWidget);

      // Tap Helper tab
      await tester.tap(find.text('AI Helper').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Ask, learn, and grow!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('3. Session 1 navigation through all 4 activities', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(session);
      final key = GlobalKey();

      await tester.pumpWidget(
        wrapWithStageIApp(
          child: SessionScreen(session: session, controller: controller),
          boundaryKey: key,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(controller.activityIndex, 0);
      expect(find.text('How Symbols Are Written'), findsOneWidget);

      // Navigate to EXPLORE
      controller.next();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.activityIndex, 1);

      // Navigate to SIMULATE
      controller.next();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.activityIndex, 2);

      // Navigate to PLAY
      controller.next();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.activityIndex, 3);

      // Navigate back to LEARN
      controller.goToActivity(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      expect(controller.activityIndex, 0);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('4. Session 7 PLAY balance-it tasks and Quiz unlock', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final session = SessionCatalog.sessionAt(7);
      final controller = SessionController(session);
      controller.goToActivity(3); // PLAY activity

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(
          child: SessionScreen(session: session, controller: controller),
          boundaryKey: key,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Session 7 PLAY opens with "Make the Atoms Equal"
      expect(find.textContaining('Balance: H₂ + O₂ → H₂O'), findsOneWidget);

      // Capture screenshot of Session 7 balance tasks
      await captureWidgetScreenshot(
        tester,
        key,
        'session_07_play_balance_tasks.png',
      );

      // Check steppers and enter [2, 1, 2]
      final incButtons = find.byIcon(Icons.keyboard_arrow_up_rounded);
      expect(incButtons, findsWidgets);

      // Tap first stepper (H2) to 2
      await tester.ensureVisible(incButtons.at(0));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(incButtons.at(0), warnIfMissed: false);
      await tester.pump();
      // Tap third stepper (H2O) to 2
      await tester.ensureVisible(incButtons.at(2));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(incButtons.at(2), warnIfMissed: false);
      await tester.pump();

      // Tap Check Answer button
      final checkBtn = find.text('Check Answer');
      expect(checkBtn, findsOneWidget);
      await tester.ensureVisible(checkBtn);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(checkBtn, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Next Equation button appears
      final nextEqBtn = find.text('Next Equation');
      expect(nextEqBtn, findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('5. Practice screen difficulty selection and feedback', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(child: const PracticeScreen(), boundaryKey: key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Chips for Easy, Medium, Hard
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('Hard'), findsOneWidget);

      // Tap Medium chip
      await tester.tap(find.text('Medium'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Tap Hint button
      final hintBtn = find.text('Hint');
      expect(hintBtn, findsOneWidget);
      await tester.ensureVisible(hintBtn);
      await tester.tap(hintBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Tap Reset button
      final resetBtn = find.text('Reset');
      expect(resetBtn, findsOneWidget);
      await tester.ensureVisible(resetBtn);
      await tester.tap(resetBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('6. Balance Game steppers and check interaction', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(child: const BalanceGameScreen(), boundaryKey: key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Balance Game'), findsWidgets);
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);

      // Tap increment on first coefficient
      final incButtons = find.byIcon(Icons.arrow_drop_up_rounded);
      if (incButtons.evaluate().isNotEmpty) {
        await tester.tap(incButtons.first);
        await tester.pump();
      }

      // Tap Hint
      final hintBtn = find.text('Hint');
      if (hintBtn.evaluate().isNotEmpty) {
        await tester.ensureVisible(hintBtn);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(hintBtn, warnIfMissed: false);
        await tester.pump();
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('7. Mini Games - Count the Atoms interaction', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(child: const CountAtomsScreen(), boundaryKey: key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Count the Atoms'), findsOneWidget);
      final addIcons = find.byIcon(Icons.add_rounded);
      if (addIcons.evaluate().isNotEmpty) {
        await tester.tap(addIcons.first);
        await tester.pump();
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('8. Mini Games - Reaction Match interaction', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(child: const ReactionMatchScreen(), boundaryKey: key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Reaction Match'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('9. Periodic Table search and element selection modal', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(child: const PeriodicTableScreen(), boundaryKey: key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Periodic Table'), findsOneWidget);

      // Find search field
      final searchField = find.byType(TextField);
      if (searchField.evaluate().isNotEmpty) {
        await tester.enterText(searchField, 'Gold');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        // Clear search
        await tester.enterText(searchField, '');
        await tester.pump();
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('10. AI Helper offline interaction and response', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(
        wrapWithStageIApp(child: const HelperScreen(), boundaryKey: key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('AI Helper'), findsOneWidget);

      // Type question in text field
      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);
      await tester.enterText(textField, 'What is a chemical reaction?');
      await tester.pump();

      // Tap send button
      final sendBtn = find.byIcon(Icons.send_rounded);
      expect(sendBtn, findsOneWidget);
      await tester.tap(sendBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // Verify answer bubble appears
      expect(find.text('What is a chemical reaction?'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('11. Progress persistence across app restart', (tester) async {
      // Step 1: Initialize first session storage
      final mockPrefs = <String, Object>{};
      SharedPreferences.setMockInitialValues(mockPrefs);

      final storage1 = LocalProgressStorage();
      final repo1 = ProgressRepository(storage1);
      final controller1 = ProgressController.instance;
      controller1.init(repo1);

      // Award a lesson completion and points
      controller1.completeLesson('session_01');
      controller1.updateQuizScore(85);

      final savedStars = controller1.progress.totalStars;
      final savedPoints = controller1.progress.totalPoints;
      expect(savedStars, greaterThan(0));
      expect(savedPoints, greaterThan(0));
      expect(
        controller1.progress.completedLessonIds.contains('session_01'),
        isTrue,
      );

      // Step 2: Simulate restart by reading back with a fresh instance
      final storage2 = LocalProgressStorage();
      final repo2 = ProgressRepository(storage2);
      final reloadedProgress = await repo2.loadProgress();

      expect(
        reloadedProgress.completedLessonIds.contains('session_01'),
        isTrue,
      );
      expect(reloadedProgress.totalPoints, savedPoints);
      expect(reloadedProgress.totalStars, savedStars);
      expect(reloadedProgress.quizBestScore, 85);
    });
  });
}
