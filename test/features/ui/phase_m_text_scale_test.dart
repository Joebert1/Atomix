import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/helper/helper_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/progress_screen.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';

Widget _wrapWithTextScale(
  Widget child, {
  double width = 360,
  double textScale = 1.5,
}) {
  final baseTheme = AppTheme.lightTheme;
  return MaterialApp(
    theme: baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamilyFallback: const ['Segoe UI Symbol', 'Roboto'],
      ),
    ),
    debugShowCheckedModeBanner: false,
    builder: (context, view) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: view!,
    ),
    home: child,
  );
}

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Phase M — 1.5x Text-Scaling Regression Coverage for Feature Screens', () {
    const viewports = [360.0, 390.0, 412.0];

    // 1. HelperScreen at 1.5x text scale
    for (final w in viewports) {
      testWidgets(
        'HelperScreen survives 1.5x text scale at width ${w.toInt()}',
        (tester) async {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            _wrapWithTextScale(const HelperScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('AI Helper'), findsOneWidget);
          expect(find.text('Suggested Questions'), findsOneWidget);
          expect(find.text('Hint Level:'), findsOneWidget);

          // Verify bottom composer and hint chips are reachable
          expect(find.text('1 (Basic)'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    // 2. QuizScreen at 1.5x text scale
    for (final w in viewports) {
      testWidgets('QuizScreen survives 1.5x text scale at width ${w.toInt()}', (
        tester,
      ) async {
        tester.view.physicalSize = Size(w * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrapWithTextScale(const QuizScreen(), width: w),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Quiz'), findsOneWidget);
        expect(find.textContaining('Question 1/'), findsOneWidget);

        // Scroll down to verify answer choices C, D, and submit button are reachable
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -500),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Next Question'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    // 3. PeriodicTableScreen at 1.5x text scale
    for (final w in viewports) {
      testWidgets(
        'PeriodicTableScreen survives 1.5x text scale at width ${w.toInt()}',
        (tester) async {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            _wrapWithTextScale(const PeriodicTableScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Periodic Table'), findsOneWidget);
          expect(
            find.text(w <= 360 ? 'Search' : 'Search elements...'),
            findsOneWidget,
          );
          expect(
            find.text(w <= 360 ? 'Category' : 'All Categories'),
            findsOneWidget,
          );
          expect(find.text('Fit All'), findsOneWidget);

          expect(tester.takeException(), isNull);
        },
      );
    }

    // 4. ProgressScreen at 1.5x text scale
    for (final w in viewports) {
      testWidgets(
        'ProgressScreen survives 1.5x text scale at width ${w.toInt()}',
        (tester) async {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            _wrapWithTextScale(const ProgressScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Your Learning Journey'), findsOneWidget);
          expect(find.text('Activity Details'), findsOneWidget);

          // Scroll down to reach Reset Progress button
          await tester.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -600),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Reset Progress'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    // 5. PracticeScreen at 1.5x text scale
    for (final w in viewports) {
      testWidgets(
        'PracticeScreen survives 1.5x text scale at width ${w.toInt()}',
        (tester) async {
          tester.view.physicalSize = Size(w * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            _wrapWithTextScale(const PracticeScreen(), width: w),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Practice Problems'), findsOneWidget);
          expect(find.text('Easy'), findsOneWidget);

          // Scroll down to verify action buttons are reachable
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -500),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Check'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group(
    'Phase M — 1.5x Text-Scaling Regression Coverage for Shared Activity Renderers',
    () {
      // Helper to host an activity in a scrollable view at 1.5x scale
      Future<void> pumpActivityAtScale(
        WidgetTester tester,
        int sessionNumber,
        int activityIndex, {
        double width = 360,
        double textScale = 1.5,
      }) async {
        tester.view.physicalSize = Size(width * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final session = SessionCatalog.sessionAt(sessionNumber);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _wrapWithTextScale(
            Scaffold(
              body: SingleChildScrollView(
                child: ActivityHost(
                  activity: session.activities[activityIndex],
                  controller: controller,
                ),
              ),
            ),
            width: width,
            textScale: textScale,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      // Shared Renderer 1: LessonActivityView (Session 5 LEARN)
      testWidgets('LessonActivityView survives 1.5x text scale (S5 LEARN)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 5, 0, width: 360);
        expect(
          find.textContaining('What Is a Chemical Reaction?'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 2: AtomBuilderView (Session 1 SIMULATE)
      testWidgets('AtomBuilderView survives 1.5x text scale (S1 SIMULATE)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 1, 2, width: 360);
        expect(find.textContaining('Build an Atom'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 3: MatchGameView (Session 1 PLAY)
      testWidgets('MatchGameView survives 1.5x text scale (S1 PLAY)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 1, 3, width: 360);
        expect(find.textContaining('Symbol Match'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 4: AtomCounterView (Session 2 SIMULATE)
      testWidgets('AtomCounterView survives 1.5x text scale (S2 SIMULATE)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 2, 2, width: 360);
        expect(find.textContaining('Atom Counter'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 5: FormulaBuildView (Session 3 SIMULATE)
      testWidgets('FormulaBuildView survives 1.5x text scale (S3 SIMULATE)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 3, 2, width: 360);
        expect(find.textContaining('Build the Target'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 6: ReactionBenchView (Session 4 EXPLORE)
      testWidgets('ReactionBenchView survives 1.5x text scale (S4 EXPLORE)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 4, 1, width: 360);
        expect(find.textContaining('Reaction Bench'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 7: RearrangeView (Session 4 SIMULATE)
      testWidgets('RearrangeView survives 1.5x text scale (S4 SIMULATE)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 4, 2, width: 360);
        expect(find.textContaining('Rebuild the Products'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 8: ClassifyActivityView (Session 6 EXPLORE)
      testWidgets(
        'ClassifyActivityView survives 1.5x text scale (S6 EXPLORE)',
        (tester) async {
          await pumpActivityAtScale(tester, 6, 1, width: 360);
          expect(
            find.textContaining('Balanced or Unbalanced?'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );

      // Shared Renderer 9: BalanceTaskRunner (Session 7 SIMULATE)
      testWidgets('BalanceTaskRunner survives 1.5x text scale (S7 SIMULATE)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 7, 2, width: 360);
        expect(find.textContaining('Adjust the Coefficients'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      // Shared Renderer 10: QuizView (Session 7 PLAY)
      testWidgets('QuizView survives 1.5x text scale (S7 PLAY)', (
        tester,
      ) async {
        await pumpActivityAtScale(tester, 7, 3, width: 360);
        expect(find.textContaining('Make the Atoms Equal'), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    },
  );

  group(
    'Phase M — Task C: Periodic Table Fit All & Zoom Usability Verification',
    () {
      testWidgets(
        'Fit All zooms out to macroscopic view and zooms back to detail',
        (tester) async {
          tester.view.physicalSize = const Size(360 * 2, 800 * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            _wrapWithTextScale(const PeriodicTableScreen(), width: 360),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          final ivFinder = find.byType(InteractiveViewer);
          expect(ivFinder, findsOneWidget);

          final ivWidget = tester.widget<InteractiveViewer>(ivFinder);
          expect(ivWidget.minScale, equals(0.25));

          // Initial state: element cards are rendered
          expect(find.text('H'), findsOneWidget);
          expect(find.text('Hydrogen'), findsOneWidget);

          // Tap Fit All
          await tester.tap(find.text('Fit All'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // In Fit All state, no exceptions thrown
          expect(tester.takeException(), isNull);

          // Tap Fit All again to zoom back in
          await tester.tap(find.text('Fit All'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Elements remain fully readable and interactive
          expect(find.text('H'), findsOneWidget);
          expect(find.text('Hydrogen'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    },
  );
}
