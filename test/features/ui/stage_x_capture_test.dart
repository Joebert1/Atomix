import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/mini_games/screens/reaction_match_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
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

Future<void> _captureStageXScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String fileName, {
  double pixelRatio = 1.0,
}) async {
  final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    throw StateError('RenderRepaintBoundary not found for key: $boundaryKey');
  }

  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode image to PNG for $fileName');
    }

    final outDir = Directory('reference/stage_x_evidence');
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }

    final file = File('reference/stage_x_evidence/$fileName');
    file.writeAsBytesSync(byteData.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadStageIFonts();
  });

  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'soundOn': true});
    await AudioController.instance.init();
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
  });

  testWidgets('Capture 1: SessionScreen Guidance Banner & Nav Row', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final key = GlobalKey();
    final session = SessionCatalog.sessionAt(1);
    final controller = SessionController(session, progress: progress);
    controller.goToActivity(3);

    await tester.pumpWidget(_wrap(SessionScreen(session: session, controller: controller), key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Scroll down to show navigation row and guidance banner
    await tester.scrollUntilVisible(
      find.text('Session Complete'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await _captureStageXScreenshot(tester, key, 'stage_x_session_guidance_banner.png');
  });

  testWidgets('Capture 2: QuizScreen Non-Color Radio Indicators & Selected State', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final key = GlobalKey();
    await tester.pumpWidget(_wrap(const QuizScreen(), key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Select option A
    await tester.tap(find.text('A').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await _captureStageXScreenshot(tester, key, 'stage_x_quiz_non_color_indicators.png');
  });

  testWidgets('Capture 3: PracticeScreen Stepper Touch Targets & Difficulty Chips', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final key = GlobalKey();
    await tester.pumpWidget(_wrap(const PracticeScreen(), key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Select Medium difficulty chip
    await tester.tap(find.text('Medium'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await _captureStageXScreenshot(tester, key, 'stage_x_practice_stepper_accessibility.png');
  });

  testWidgets('Capture 4: PeriodicTableScreen Fit All & Category Chips', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final key = GlobalKey();
    await tester.pumpWidget(_wrap(const PeriodicTableScreen(), key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await _captureStageXScreenshot(tester, key, 'stage_x_periodic_table_fit_all.png');
  });

  testWidgets('Capture 5: ReactionMatchScreen Card Touch Targets & Selection Badges', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final key = GlobalKey();
    await tester.pumpWidget(_wrap(const ReactionMatchScreen(), key));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap first card to select
    final card = find.byType(InkWell).first;
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await _captureStageXScreenshot(tester, key, 'stage_x_reaction_match_cards.png');
  });
}
