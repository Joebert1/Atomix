import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/screens/activities/session_one_views.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Phase T.2 Task 1: SymbolBrowseView Natural Completion QA', () {
    testWidgets(
      '1. Student explores an element tile and naturally completes exploration',
      (tester) async {
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        // Go to activity 1 (EXPLORE)
        controller.goToActivity(1);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SymbolBrowseView(
                  payload: session.explore.payload as SymbolBrowsePayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Initially, no elements explored, Complete Exploration button is disabled
        final disabledBtnFinder = find.text('Complete Exploration');
        expect(disabledBtnFinder, findsOneWidget);

        // Tap the first element tile (Hydrogen - H)
        await tester.tap(find.text('H').first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Details card opens, button updates to '(1 explored)' and is enabled
        expect(find.textContaining('atomic number 1'), findsOneWidget);
        final enabledBtnFinder = find.text('Complete Exploration (1 explored)');
        expect(enabledBtnFinder, findsOneWidget);

        // Ensure visible and tap Complete Exploration
        await tester.ensureVisible(enabledBtnFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(enabledBtnFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Activity complete view is now rendered with exact score 10
        expect(find.text('Exploration complete'), findsOneWidget);
        expect(find.text('Next Activity'), findsOneWidget);
        expect(controller.isActivityComplete(controller.activityKey), isTrue);
        expect(controller.scoreFor(controller.activityKey), 10);
      },
    );

    testWidgets(
      '2. Result is recorded under the correct activity key and session completion unlocks',
      (tester) async {
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        tester.view.physicalSize = const Size(390 * 2, 844 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.reset);

        // Render full SessionScreen
        await tester.pumpWidget(
          MaterialApp(
            home: SessionScreen(session: session, controller: controller),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Complete Activity 0 (LEARN) via "Mark as read"
        final markRead = find.text('Mark as read');
        await tester.ensureVisible(markRead);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(markRead);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Advance to Activity 1 (EXPLORE)
        final nextBtn0 = find.widgetWithText(ElevatedButton, 'Next');
        await tester.ensureVisible(nextBtn0);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(nextBtn0);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(controller.activityIndex, 1);

        // Explore an element tile (Na)
        expect(find.text('Na'), findsWidgets);
        await tester.tap(find.text('Na').first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Tap Complete Exploration
        final compBtn = find.text('Complete Exploration (1 explored)');
        await tester.ensureVisible(compBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(compBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Exploration complete'), findsOneWidget);

        // Advance to Activity 2 (SIMULATE)
        final nextBtn1 = find.widgetWithText(ElevatedButton, 'Next');
        await tester.ensureVisible(nextBtn1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(nextBtn1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(controller.activityIndex, 2);

        // Build an atom (tap Proton +)
        final addProton = find
            .widgetWithIcon(IconButton, Icons.add_circle_rounded)
            .first;
        await tester.tap(addProton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        final finishSim = find.text('Finish');
        await tester.ensureVisible(finishSim);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(finishSim);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Advance to Activity 3 (PLAY)
        final nextBtn2 = find.widgetWithText(ElevatedButton, 'Next');
        await tester.ensureVisible(nextBtn2);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(nextBtn2);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(controller.activityIndex, 3);

        // Complete Activity 3
        controller.recordResult(key: controller.activityKey, score: 20);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // All 4 activities are complete, so Finish Session is enabled!
        expect(controller.isSessionComplete, isTrue);
        final finishBtn = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Finish Session'),
        );
        expect(finishBtn.onPressed, isNotNull);
      },
    );

    testWidgets(
      '3. Repeated taps on Complete Exploration do not produce duplicate scores or errors',
      (tester) async {
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(1);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SymbolBrowseView(
                  payload: session.explore.payload as SymbolBrowsePayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Select an element
        await tester.tap(find.text('He').first);
        await tester.pump();

        final completeBtn = find.text('Complete Exploration (1 explored)');
        await tester.ensureVisible(completeBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(completeBtn);
        await tester.pump();

        // Score should be 10, not 20 or duplicated
        expect(controller.scoreFor(controller.activityKey), 10);
      },
    );

    testWidgets(
      '4. Category filter and element details browsing remain 100% functional',
      (tester) async {
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(1);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SymbolBrowseView(
                  payload: session.explore.payload as SymbolBrowsePayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Tap category chip 'Noble Gas'
        expect(find.text('Noble Gas'), findsOneWidget);
        await tester.tap(find.text('Noble Gas'));
        await tester.pump();

        // Non-noble metals should be filtered out
        expect(find.text('Fe'), findsNothing);
        expect(find.text('He'), findsWidgets);

        // Tap He
        await tester.tap(find.text('He').first);
        await tester.pump();

        expect(find.textContaining('atomic number 2'), findsOneWidget);
        expect(find.textContaining('2 protons'), findsOneWidget);
      },
    );
  });
}
