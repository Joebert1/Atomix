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
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/progress/progress_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/helper/helper_screen.dart';
import 'package:atomix/features/mini_games/screens/count_atoms_screen.dart';
import 'package:atomix/features/mini_games/screens/reaction_match_screen.dart';
import 'package:atomix/features/mini_games/screens/fix_equation_screen.dart';
import 'package:atomix/features/mini_games/screens/coefficient_challenge_screen.dart';
import 'stage_i_test_helpers.dart';

Widget _wrapApp({required Widget child, required GlobalKey boundaryKey}) {
  final baseTheme = AppTheme.lightTheme;
  return MaterialApp(
    theme: baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamilyFallback: const ['Segoe UI Symbol', 'Roboto'],
      ),
    ),
    debugShowCheckedModeBanner: false,
    home: RepaintBoundary(key: boundaryKey, child: child),
  );
}

Future<void> _captureScreen(
  WidgetTester tester,
  Widget screen,
  String subfolder,
  String fileName, {
  double width = 390.0,
  double height = 844.0,
  Duration pumpDelay = const Duration(milliseconds: 300),
  Duration settleDelay = const Duration(milliseconds: 400),
  Future<void> Function(WidgetTester tester)? onAfterPump,
}) async {
  tester.view.physicalSize = Size(width * 2, height * 2);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final key = GlobalKey();
  await tester.pumpWidget(_wrapApp(child: screen, boundaryKey: key));
  await tester.pump();
  if (pumpDelay > Duration.zero) await tester.pump(pumpDelay);
  if (onAfterPump != null) await onAfterPump(tester);
  if (settleDelay > Duration.zero) await tester.pump(settleDelay);

  final boundary =
      key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    throw StateError('RenderRepaintBoundary not found for $fileName');
  }

  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode image to PNG for $fileName');
    }

    final outDir = Directory('reference/readability_evidence/$subfolder');
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }

    final file = File('reference/readability_evidence/$subfolder/$fileName');
    file.writeAsBytesSync(byteData.buffer.asUint8List());
  });

  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  const mode = String.fromEnvironment('CAPTURE_MODE', defaultValue: 'post_fix');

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

  group('Capture Readability Remediation Evidence ($mode)', () {
    // 1. Session 5 LEARN (Chemical equations + explanatory paragraphs)
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Session 5 LEARN at width ${w.toInt()}', (tester) async {
        final s = SessionCatalog.sessionAt(5);
        await _captureScreen(
          tester,
          SessionScreen(session: s),
          mode,
          'session_05_learn_${w.toInt()}.png',
          width: w,
        );
      });
    }

    // 2. Session 1 LEARN (Prose, rules, symbols)
    testWidgets('Session 1 LEARN at width 390', (tester) async {
      final s = SessionCatalog.sessionAt(1);
      await _captureScreen(
        tester,
        SessionScreen(session: s),
        mode,
        'session_01_learn_390.png',
        width: 390,
      );
    });

    // 3. Practice Screen (Feedback, controls, table)
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Practice Screen at width ${w.toInt()}', (tester) async {
        await _captureScreen(
          tester,
          const PracticeScreen(),
          mode,
          'practice_screen_${w.toInt()}.png',
          width: w,
        );
      });
    }

    // 4. Quiz Screen (Category badge, progress card, choices)
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Quiz Screen at width ${w.toInt()}', (tester) async {
        await _captureScreen(
          tester,
          const QuizScreen(),
          mode,
          'quiz_screen_${w.toInt()}.png',
          width: w,
        );
      });
    }

    // 5. Progress Screen (Header, stats, details)
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Progress Screen at width ${w.toInt()}', (tester) async {
        await _captureScreen(
          tester,
          const ProgressScreen(),
          mode,
          'progress_screen_${w.toInt()}.png',
          width: w,
        );
      });
    }

    // 6. Periodic Table Screen
    testWidgets('Periodic Table Screen at width 390', (tester) async {
      await _captureScreen(
        tester,
        const PeriodicTableScreen(),
        mode,
        'periodic_table_390.png',
        width: 390,
      );
    });

    // 7. AI Helper Screen
    testWidgets('Helper Screen at width 390', (tester) async {
      await _captureScreen(
        tester,
        const HelperScreen(),
        mode,
        'helper_screen_390.png',
        width: 390,
      );
    });

    testWidgets('Helper Screen Scrolled at width 390', (tester) async {
      await _captureScreen(
        tester,
        const HelperScreen(),
        mode,
        'helper_screen_scrolled_390.png',
        width: 390,
        onAfterPump: (tester) async {
          final scrollable = find.byType(SingleChildScrollView);
          await tester.drag(scrollable, const Offset(0, -600));
          await tester.pump(const Duration(milliseconds: 300));
        },
      );
    });

    // 8. Mini-Games
    testWidgets('Count Atoms Mini-Game at width 390', (tester) async {
      await _captureScreen(
        tester,
        const CountAtomsScreen(),
        mode,
        'mini_count_atoms_390.png',
        width: 390,
      );
    });

    testWidgets('Reaction Match Mini-Game at width 390', (tester) async {
      await _captureScreen(
        tester,
        const ReactionMatchScreen(),
        mode,
        'mini_reaction_match_390.png',
        width: 390,
      );
    });

    testWidgets('Fix Equation Mini-Game at width 390', (tester) async {
      await _captureScreen(
        tester,
        const FixEquationScreen(),
        mode,
        'mini_fix_equation_390.png',
        width: 390,
      );
    });

    testWidgets('Coefficient Challenge Mini-Game at width 390', (tester) async {
      await _captureScreen(
        tester,
        const CoefficientChallengeScreen(),
        mode,
        'mini_coefficient_390.png',
        width: 390,
      );
    });
  });
}
