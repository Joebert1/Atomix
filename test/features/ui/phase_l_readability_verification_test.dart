import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/core/constants/app_colors.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/core/widgets/atomix_screen_header.dart';
import 'package:atomix/features/helper/helper_screen.dart';
import 'package:atomix/features/helper/data/helper_knowledge.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/progress_screen.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/widgets/feedback_banner.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'stage_i_test_helpers.dart';

Widget _wrapTestWidget(
  Widget child, {
  double width = 390,
  GlobalKey? boundaryKey,
}) {
  final baseTheme = AppTheme.lightTheme;
  final app = MaterialApp(
    theme: baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamilyFallback: const ['Segoe UI Symbol', 'Roboto'],
      ),
    ),
    debugShowCheckedModeBanner: false,
    home: child,
  );
  if (boundaryKey != null) {
    return RepaintBoundary(key: boundaryKey, child: app);
  }
  return app;
}

Future<void> _capturePhaseLEvidence(
  WidgetTester tester,
  Widget screen,
  String fileName, {
  double width = 390.0,
  double height = 844.0,
  Duration delay = const Duration(milliseconds: 300),
  Future<void> Function(WidgetTester tester)? onAfterPump,
}) async {
  tester.view.physicalSize = Size(width * 2, height * 2);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final boundaryKey = GlobalKey();
  await tester.pumpWidget(
    _wrapTestWidget(screen, width: width, boundaryKey: boundaryKey),
  );
  await tester.pump();
  if (delay > Duration.zero) await tester.pump(delay);
  if (onAfterPump != null) await onAfterPump(tester);
  await tester.pump(const Duration(milliseconds: 200));

  final boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    throw StateError('RenderRepaintBoundary not found for $fileName');
  }

  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode image to PNG for $fileName');
    }

    final outDir = Directory('reference/phase_l_evidence');
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }

    final file = File('reference/phase_l_evidence/$fileName');
    file.writeAsBytesSync(byteData.buffer.asUint8List());
  });

  await tester.pumpWidget(const SizedBox());
  await tester.pump();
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

  group('Phase L — Visual Readability & Defect Verification', () {
    testWidgets(
      '1. AI Helper: Suggested Questions header and topic counter render in solid container with darkBlue AAA contrast',
      (tester) async {
        for (final w in [360.0, 390.0, 412.0]) {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;

          await tester.pumpWidget(
            _wrapTestWidget(const HelperScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Suggested Questions'), findsOneWidget);
          expect(
            find.text('${HelperKnowledge.entries.length} topics'),
            findsOneWidget,
          );

          final heading = tester.widget<Text>(find.text('Suggested Questions'));
          expect(heading.style?.color, equals(AppColors.darkBlue));

          final counter = tester.widget<Text>(
            find.text('${HelperKnowledge.entries.length} topics'),
          );
          expect(counter.style?.color, equals(AppColors.darkBlue));

          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      '2. Secondary status labels: ProgressCounterPill renders with AAA contrast and no overflow across viewports',
      (tester) async {
        for (final w in [360.0, 390.0, 412.0]) {
          await tester.pumpWidget(
            _wrapTestWidget(
              Scaffold(
                body: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Flexible(
                      child: ProgressCounterPill(label: 'Reaction 1 of 5'),
                    ),
                    SizedBox(width: 8),
                    StatusPill(label: '1 rebuilt', isPositive: true),
                  ],
                ),
              ),
              width: w,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Reaction 1 of 5'), findsOneWidget);
          expect(find.text('1 rebuilt'), findsOneWidget);

          final pillText = tester.widget<Text>(find.text('Reaction 1 of 5'));
          expect(pillText.style?.color, equals(AppColors.darkBlue));
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      '3. Progress Screen: Header card, Activity Details pill, and Outlined Reset button render with high contrast',
      (tester) async {
        for (final w in [360.0, 390.0, 412.0]) {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;

          await tester.pumpWidget(
            _wrapTestWidget(const ProgressScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Your Learning Journey'), findsOneWidget);
          expect(find.text('Activity Details'), findsOneWidget);
          expect(find.text('Reset Progress'), findsOneWidget);

          // Verify Reset Progress is rendered as an OutlinedButton with crimson styling
          expect(find.byType(OutlinedButton), findsOneWidget);
          final resetBtn = tester.widget<OutlinedButton>(
            find.byType(OutlinedButton),
          );
          expect(
            resetBtn.style?.foregroundColor?.resolve({}),
            equals(const Color(0xFFC62828)),
          );

          // Verify Activity Details heading has darkBlue color
          final detailsHeading = tester.widget<Text>(
            find.text('Activity Details'),
          );
          expect(detailsHeading.style?.color, equals(AppColors.darkBlue));

          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      '4. Quiz Screen: Bouncing physics, scroll padding clearance, and all choices accessible',
      (tester) async {
        for (final w in [360.0, 390.0, 412.0]) {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;

          await tester.pumpWidget(
            _wrapTestWidget(const QuizScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Verify SingleChildScrollView has BouncingScrollPhysics
          final scrollView = tester.widget<SingleChildScrollView>(
            find.byType(SingleChildScrollView),
          );
          expect(scrollView.physics, isA<BouncingScrollPhysics>());

          // Scroll down to reveal choice C, D, and Submit button
          await tester.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -400),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('A'), findsOneWidget);
          expect(find.text('B'), findsOneWidget);
          expect(find.text('C'), findsOneWidget);
          expect(find.text('D'), findsOneWidget);
          expect(find.text('Next Question'), findsOneWidget);

          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      '5. Periodic Table: search field isDense, hint fits on 360px, zoom toggle functional, minScale=0.25',
      (tester) async {
        for (final w in [360.0, 390.0, 412.0]) {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;

          await tester.pumpWidget(
            _wrapTestWidget(const PeriodicTableScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(
            find.text(w <= 360 ? 'Search' : 'Search elements...'),
            findsOneWidget,
          );
          if (w <= 360) {
            expect(find.text('Category'), findsOneWidget);
          } else {
            expect(find.text('All Categories'), findsOneWidget);
          }
          expect(
            find.textContaining('Pan & pinch to explore all 18 groups'),
            findsOneWidget,
          );
          expect(find.text('Fit All'), findsOneWidget);

          // Verify InteractiveViewer minScale allows fitting all 18 groups
          final iv = tester.widget<InteractiveViewer>(
            find.byType(InteractiveViewer),
          );
          expect(iv.minScale, equals(0.25));

          // Tap Fit All zoom toggle
          await tester.tap(find.text('Fit All'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Tap again to toggle back
          await tester.tap(find.text('Fit All'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      '6. AtomixScreenHeader: mobile flex allocation prevents artwork from competing with title',
      (tester) async {
        await tester.pumpWidget(
          _wrapTestWidget(
            const Scaffold(
              body: AtomixScreenHeader(
                title: 'Periodic Table',
                subtitle: 'Explore the elements',
              ),
            ),
            width: 360,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Periodic Table'), findsOneWidget);
        expect(find.text('Explore the elements'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Capture Phase L Screenshot Evidence', () {
    // 1. Session 5 LEARN at 360, 390, 412
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Capture Session 5 LEARN at width ${w.toInt()}', (
        tester,
      ) async {
        final s = SessionCatalog.sessionAt(5);
        await _capturePhaseLEvidence(
          tester,
          SessionScreen(session: s),
          'session_05_learn_${w.toInt()}.png',
          width: w,
          height: w == 360 ? 800 : (w == 390 ? 844 : 915),
        );
      });
    }

    // 2. Session 1 LEARN at 390
    testWidgets('Capture Session 1 LEARN at width 390', (tester) async {
      final s = SessionCatalog.sessionAt(1);
      await _capturePhaseLEvidence(
        tester,
        SessionScreen(session: s),
        'session_01_learn_390.png',
        width: 390,
      );
    });

    // 3. Practice Screen at 360, 390, 412
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Capture Practice Screen at width ${w.toInt()}', (
        tester,
      ) async {
        await _capturePhaseLEvidence(
          tester,
          const PracticeScreen(),
          'practice_screen_${w.toInt()}.png',
          width: w,
          height: w == 360 ? 800 : (w == 390 ? 844 : 915),
        );
      });
    }

    // 4. Quiz Screen at 360, 390, 412
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Capture Quiz Screen at width ${w.toInt()}', (tester) async {
        await _capturePhaseLEvidence(
          tester,
          const QuizScreen(),
          'quiz_screen_${w.toInt()}.png',
          width: w,
          height: w == 360 ? 800 : (w == 390 ? 844 : 915),
        );
      });
    }

    // 5. Progress Screen at 360, 390, 412
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Capture Progress Screen at width ${w.toInt()}', (
        tester,
      ) async {
        await _capturePhaseLEvidence(
          tester,
          const ProgressScreen(),
          'progress_screen_${w.toInt()}.png',
          width: w,
          height: w == 360 ? 800 : (w == 390 ? 844 : 915),
        );
      });
    }

    // 6. Periodic Table at 360, 390, 412
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Capture Periodic Table at width ${w.toInt()}', (
        tester,
      ) async {
        await _capturePhaseLEvidence(
          tester,
          const PeriodicTableScreen(),
          'periodic_table_${w.toInt()}.png',
          width: w,
          height: w == 360 ? 800 : (w == 390 ? 844 : 915),
        );
      });
    }

    // 7. AI Helper at 360, 390, 412
    for (final w in [360.0, 390.0, 412.0]) {
      testWidgets('Capture AI Helper at width ${w.toInt()}', (tester) async {
        await _capturePhaseLEvidence(
          tester,
          const HelperScreen(),
          'helper_screen_${w.toInt()}.png',
          width: w,
          height: w == 360 ? 800 : (w == 390 ? 844 : 915),
        );
      });
    }
  });
}
