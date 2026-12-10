import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/home/home_screen.dart';
import 'package:atomix/features/learn/learn_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/balance_game/balance_game_screen.dart';
import 'package:atomix/features/mini_games/screens/reaction_match_screen.dart';
import 'package:atomix/features/mini_games/screens/count_atoms_screen.dart';
import 'package:atomix/features/mini_games/screens/coefficient_challenge_screen.dart';
import 'package:atomix/features/mini_games/screens/fix_equation_screen.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'stage_i_test_helpers.dart';

Widget _wrap(Widget child, GlobalKey key) {
  final baseTheme = AppTheme.lightTheme;
  return MaterialApp(
    theme: baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamilyFallback: const ['Segoe UI Symbol', 'Roboto'],
      ),
    ),
    debugShowCheckedModeBanner: false,
    home: RepaintBoundary(key: key, child: child),
  );
}

Future<void> _captureStageMScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String fileName, {
  double pixelRatio = 1.0,
}) async {
  final boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    throw StateError('RenderRepaintBoundary not found for key: $boundaryKey');
  }

  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode image to PNG for $fileName');
    }

    final outDir = Directory('reference/stage_m_evidence');
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }

    final file = File('reference/stage_m_evidence/$fileName');
    file.writeAsBytesSync(byteData.buffer.asUint8List());
  });
}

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
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Stage M Visual Evidence Capture', () {
    testWidgets('1. Capture Home Screen', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const HomeScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'home_screen.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('2. Capture Session Selection (LearnScreen)', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const LearnScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(
        tester,
        key,
        'session_selection_learn.png',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('3. Capture Session 1 LEARN (3D Atomic Visualizer)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(
        session,
        progress: ProgressController.instance,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(SessionScreen(session: session, controller: controller), key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'session_01_learn.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets(
      '4. Capture Session 1 EXPLORE (Symbol Browse / Periodic Elements)',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 2, 844 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final key = GlobalKey();
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(
          session,
          progress: ProgressController.instance,
        );
        controller.goToActivity(1); // EXPLORE
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _wrap(SessionScreen(session: session, controller: controller), key),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1500));
        await _captureStageMScreenshot(tester, key, 'session_01_explore.png');
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
      },
    );

    testWidgets('5. Capture Session 1 SIMULATE (Atom Builder)', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(
        session,
        progress: ProgressController.instance,
      );
      controller.goToActivity(2); // SIMULATE
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(SessionScreen(session: session, controller: controller), key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'session_01_simulate.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('6. Capture Session 1 PLAY (Match Game)', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(
        session,
        progress: ProgressController.instance,
      );
      controller.goToActivity(3); // PLAY
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(SessionScreen(session: session, controller: controller), key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'session_01_play.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('7. Capture Periodic Table Standalone', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const PeriodicTableScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(
        tester,
        key,
        'periodic_table_standalone.png',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('8. Capture Periodic Table Inside LEARN / Detail State', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(
        session,
        progress: ProgressController.instance,
      );
      controller.goToActivity(1); // EXPLORE symbol browse
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(SessionScreen(session: session, controller: controller), key),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));

      // Tap an element to view details
      final elemFinder = find.text('H');
      if (elemFinder.evaluate().isNotEmpty) {
        await tester.tap(elemFinder.first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      await _captureStageMScreenshot(
        tester,
        key,
        'periodic_table_in_learn.png',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('9. Capture Balance Game Screen', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const BalanceGameScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'balance_game.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('10. Capture Reaction Match Screen', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const ReactionMatchScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'reaction_match.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('11. Capture Count Atoms Screen', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const CountAtomsScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'count_atoms.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('12. Capture Coefficient Challenge Screen', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const CoefficientChallengeScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'coefficient_challenge.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });

    testWidgets('13. Capture Fix Equation Screen', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final key = GlobalKey();
      await tester.pumpWidget(_wrap(const FixEquationScreen(), key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1500));
      await _captureStageMScreenshot(tester, key, 'fix_equation.png');
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
    });
  });
}
