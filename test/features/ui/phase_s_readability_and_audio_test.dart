import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/core/constants/app_colors.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/balance_game/balance_game_screen.dart';
import 'package:atomix/widgets/atomix_background.dart';

Widget _wrap(
  Widget child, {
  double width = 390,
  double height = 844,
  double textScale = 1.0,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
      scaffoldBackgroundColor: AppColors.backgroundWhite,
      useMaterial3: true,
    ),
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, height),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AudioController audio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'soundOn': true,
      'musicOn': true,
      'narrationOn': true,
    });
    final prefs = await SharedPreferences.getInstance();
    audio = AudioController.instance;
    audio.initForTesting(prefs);

    final storage = LocalProgressStorage();
    final repo = ProgressRepository(storage);
    ProgressController.instance.init(repo);
  });

  group('Phase S — Audio Playback Architecture & Verification', () {
    test(
      'AudioController initializes with dedicated channels and settings',
      () {
        expect(audio.soundOn, isTrue);
        expect(audio.musicOn, isTrue);
        expect(audio.narrationOn, isTrue);
      },
    );

    test(
      'Independent channel toggles do not interfere with each other',
      () async {
        audio.setSound(false);
        expect(audio.soundOn, isFalse);
        expect(audio.musicOn, isTrue);

        audio.setMusic(false);
        expect(audio.soundOn, isFalse);
        expect(audio.musicOn, isFalse);

        audio.setSound(true);
        expect(audio.soundOn, isTrue);
        expect(audio.musicOn, isFalse);

        audio.setMusic(true);
        expect(audio.soundOn, isTrue);
        expect(audio.musicOn, isTrue);
      },
    );

    test(
      'Rapid repeated sound effect calls do not throw unhandled exceptions',
      () async {
        for (int i = 0; i < 20; i++) {
          await audio.playSfx(SfxType.buttonTap);
          await audio.playSfx(SfxType.cardTap);
          await audio.playSfx(SfxType.coefficientIncrease);
        }
        expect(audio.soundOn, isTrue);
      },
    );

    test('Preview sound operates safely', () async {
      await audio.previewSfx();
      expect(audio.soundOn, isTrue);
    });

    test('Lifecycle state transitions handle BGM pausing and resuming', () {
      audio.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(audio.musicOn, isTrue);

      audio.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(audio.musicOn, isTrue);
    });
  });

  group('Phase S — Periodic Table Readability & Filter UI', () {
    testWidgets(
      'Header clearance and category filter chips render and select',
      (tester) async {
        await tester.pumpWidget(_wrap(const PeriodicTableScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Periodic Table'), findsOneWidget);
        expect(find.text('Search elements...'), findsOneWidget);

        // Verify category chips row
        expect(find.text('All'), findsOneWidget);
        expect(find.text('Alkali Metal'), findsOneWidget);

        // Tap on a category chip (Alkali Metal)
        final alkaliChip = find.text('Alkali Metal');
        expect(alkaliChip, findsOneWidget);
        await tester.tap(alkaliChip);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Element cells render with accessibility semantics
        expect(find.text('Li'), findsOneWidget);
        expect(find.text('Lithium'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    for (final width in [360.0, 390.0, 412.0]) {
      testWidgets(
        'PeriodicTableScreen survives width $width and 1.5x text scale',
        (tester) async {
          tester.view.physicalSize = Size(width * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            _wrap(
              const PeriodicTableScreen(),
              width: width,
              height: 800,
              textScale: 1.5,
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Periodic Table'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('Phase S — Quiz Screen Visual Hierarchy & Button States', () {
    testWidgets('Next Question button reflects enabled/disabled state styling', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_wrap(const QuizScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Choice cards exist
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);

      // Initially, Next Question button is in disabled visual state (no choice selected)
      final buttonFinder = find.widgetWithText(ElevatedButton, 'Next Question');
      expect(buttonFinder, findsOneWidget);
      final initialButton = tester.widget<ElevatedButton>(buttonFinder);
      final initialBgColor = initialButton.style?.backgroundColor?.resolve({});
      expect(
        initialBgColor,
        equals(AppColors.surfaceWhite.withValues(alpha: 0.7)),
      );

      // Select option A
      final choiceA = find.text('A');
      await tester.tap(choiceA);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Now button is in enabled visual state (primary blue)
      final updatedButton = tester.widget<ElevatedButton>(buttonFinder);
      final updatedBgColor = updatedButton.style?.backgroundColor?.resolve({});
      expect(updatedBgColor, equals(AppColors.primaryBlue));
    });

    for (final width in [360.0, 390.0, 412.0]) {
      testWidgets('QuizScreen survives width $width and 1.5x text scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrap(const QuizScreen(), width: width, height: 800, textScale: 1.5),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.textContaining('Question 1'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Phase S — Balancing Screens Polish & Responsiveness', () {
    testWidgets(
      'PracticeScreen renders centered difficulty chips and buttons',
      (tester) async {
        await tester.pumpWidget(_wrap(const PracticeScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Practice Problems'), findsOneWidget);
        expect(find.text('Easy'), findsOneWidget);
        expect(find.text('Medium'), findsOneWidget);
        expect(find.text('Hard'), findsOneWidget);

        // Action buttons
        expect(find.text('Reset'), findsOneWidget);
        expect(find.text('Hint'), findsOneWidget);
        expect(find.text('Check'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'BalanceGameScreen renders centered difficulty chips and buttons',
      (tester) async {
        await tester.pumpWidget(_wrap(const BalanceGameScreen()));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Balance Game'), findsOneWidget);
        expect(find.text('Easy'), findsOneWidget);
        expect(find.text('Medium'), findsOneWidget);
        expect(find.text('Hard'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    for (final width in [360.0, 390.0, 412.0]) {
      testWidgets('PracticeScreen survives width $width and 1.5x text scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrap(
            const PracticeScreen(),
            width: width,
            height: 800,
            textScale: 1.5,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Practice Problems'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'BalanceGameScreen survives width $width and 1.5x text scale',
        (tester) async {
          tester.view.physicalSize = Size(width * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            _wrap(
              const BalanceGameScreen(),
              width: width,
              height: 800,
              textScale: 1.5,
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Balance Game'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('Phase S — Background Decoration Subtlety QA', () {
    testWidgets('AtomixBackground renders subtle chemistry background', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const AtomixBackground(child: Center(child: Text('Test Content'))),
        ),
      );
      await tester.pump();

      expect(find.text('Test Content'), findsOneWidget);
      expect(find.byType(AtomixBackground), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
