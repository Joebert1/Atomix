import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/tpi_session.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';

/// The portrait phone sizes Stage H must survive.
const viewports = <Size>[Size(360, 800), Size(390, 844), Size(412, 915)];

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  /// Hosts one activity the way `session_screen.dart` really does:
  /// Scaffold > Column > ListView > ActivityHost.
  Future<void> pumpActivity(
    WidgetTester tester,
    SessionActivity activity,
    SessionController controller,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    ActivityHost(controller: controller, activity: activity),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
  }

  group('Phase 9 — all 40 activities survive the target portrait sizes', () {
    for (final size in viewports) {
      testWidgets(
        'No overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          var checked = 0;

          for (var n = 1; n <= 10; n++) {
            final session = SessionCatalog.sessionAt(n);
            for (final activity in session.activities) {
              final controller = SessionController(session, progress: progress);
              addTearDown(controller.dispose);

              await pumpActivity(tester, activity, controller, size);

              final error = tester.takeException();
              expect(
                error,
                isNull,
                reason:
                    'session $n ${activity.title} at $size overflowed: $error',
              );
              checked++;
            }
          }

          expect(checked, 40);
        },
      );
    }

    testWidgets('Every activity renders something', (tester) async {
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        for (final activity in session.activities) {
          final controller = SessionController(session, progress: progress);
          addTearDown(controller.dispose);

          await pumpActivity(
            tester,
            activity,
            controller,
            const Size(390, 844),
          );

          expect(
            find.byType(ActivityHost),
            findsOneWidget,
            reason: 'session $n ${activity.title}',
          );
          expect(
            find.byType(SizedBox),
            findsWidgets,
            reason: 'session $n ${activity.title} rendered no content',
          );
        }
      }
    });
  });

  group('Phase 6 — the session shell reaches its content', () {
    for (final size in viewports) {
      testWidgets('Session 1 shell lays out at ${size.width.toInt()}px', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: SessionScreen(session: SessionCatalog.sessionAt(1)),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        // FadeInSlide schedules chained zero-duration timers; drain them so no
        // timer outlives the test.
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }

        expect(tester.takeException(), isNull, reason: '$size');
        expect(find.text('Learning Objectives'), findsOneWidget);

        // The shell opens on the objectives and scrolls on into the activity,
        // so it must be scrollable rather than clipped.
        expect(
          find.byType(Scrollable),
          findsWidgets,
          reason: 'session shell must scroll at $size',
        );

        await tester.drag(find.byType(ListView), const Offset(0, -300));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(tester.takeException(), isNull, reason: 'scrolled $size');
      });
    }
  });
}
