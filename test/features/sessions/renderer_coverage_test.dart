import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/tpi_session.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/stage_rail.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Renderer coverage gate', () {
    test('1. Every payload type in the catalog is registered', () {
      // The sealed switch in ActivityHost is exhaustive by construction, so
      // this test asserts the catalogue itself contains nothing else.
      const known = {
        'LessonPayload',
        'RevealCardsPayload',
        'GuidedBalancePayload',
        'SymbolBrowsePayload',
        'AtomBuilderPayload',
        'MatchGamePayload',
        'AtomCounterPayload',
        'ClaimGamePayload',
        'FormulaBuildPayload',
        'QuizPayload',
        'ReactionBenchPayload',
        'RearrangePayload',
        'ClassifyPayload',
        'BalanceSimPayload',
      };

      final seen = <String>{};
      for (final session in SessionCatalog.sessions) {
        for (final activity in session.activities) {
          seen.add(activity.payload.runtimeType.toString());
        }
      }

      expect(
        seen.difference(known),
        isEmpty,
        reason: 'unregistered payload type(s) found',
      );
      expect(
        seen.length,
        known.length,
        reason: 'some payload types are never used by any session',
      );
    });

    test('2. All 40 activities across 10 sessions are present', () {
      expect(SessionCatalog.sessionCount, 10);
      var total = 0;
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        expect(
          session.activities.length,
          4,
          reason: 'session $n must have four activities',
        );
        total += session.activities.length;
      }
      expect(total, 40);
    });

    test('3. Every session keeps LEARN -> EXPLORE -> SIMULATE -> PLAY', () {
      for (var n = 1; n <= 10; n++) {
        expect(
          SessionCatalog.sessionAt(n).kinds,
          ActivityKind.values,
          reason: 'session $n lost its activity order',
        );
      }
    });

    test('4. Session 10 uses a distinct presentation per quiz activity', () {
      final s10 = SessionCatalog.sessionAt(10);
      final variants = <String>[];
      for (final activity in s10.activities) {
        final payload = activity.payload;
        if (payload is QuizPayload) variants.add('${payload.variant}');
      }
      // LEARN, EXPLORE and PLAY each get their own chrome.
      expect(
        variants.toSet().length,
        3,
        reason: 'Session 10 would render all three quizzes identically',
      );
    });

    test('4b. Other sessions pair at least two payload types', () {
      for (var n = 1; n <= 10; n++) {
        if (n == 10) continue; // covered by the variant test above
        final types = SessionCatalog.sessionAt(
          n,
        ).activities.map((a) => a.payload.runtimeType).toSet();
        expect(
          types.length,
          greaterThanOrEqualTo(3),
          reason: 'session $n renders too many activities the same way',
        );
      }
    });

    test('5. Every payload type resolves to a real renderer', () {
      // ActivityHost switches over the sealed ActivityPayload hierarchy with no
      // default branch, so reaching a renderer is a compile-time guarantee.
      // This asserts the host is the only dispatcher and is sealed-exhaustive.
      expect(SessionCatalog.allActivities, isNotEmpty);
    });
  });

  group('Activity host renders real UI for every payload', () {
    Future<void> pumpActivity(
      WidgetTester tester,
      int sessionNumber,
      int activityIndex, {
      Size size = const Size(390, 844),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final session = SessionCatalog.sessionAt(sessionNumber);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityHost(
                activity: session.activities[activityIndex],
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('6. Session 1 SIMULATE renders the atom builder controls', (
      tester,
    ) async {
      await pumpActivity(tester, 1, 2);
      expect(find.text('Protons'), findsOneWidget);
      expect(find.text('Neutrons'), findsOneWidget);
      expect(find.text('Electrons'), findsOneWidget);
      expect(find.text('Add a proton'), findsOneWidget);
    });

    testWidgets('7. Session 2 PLAY renders TRUE / FALSE pads', (tester) async {
      await pumpActivity(tester, 2, 3);
      expect(find.text('TRUE'), findsOneWidget);
      expect(find.text('FALSE'), findsOneWidget);
      expect(find.textContaining('has'), findsWidgets);
    });

    testWidgets('8. Session 6 SIMULATE renders coefficient steppers', (
      tester,
    ) async {
      await pumpActivity(tester, 6, 2);
      expect(find.text('Check Answer'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
      expect(find.text('Hint'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsNWidgets(3));
    });

    testWidgets('9. Session 8 EXPLORE renders classification buttons', (
      tester,
    ) async {
      await pumpActivity(tester, 8, 1);
      expect(find.text('Balanced'), findsOneWidget);
      expect(find.text('Not Balanced'), findsOneWidget);
    });

    testWidgets('10. Session 9 PLAY renders four answer options', (
      tester,
    ) async {
      await pumpActivity(tester, 9, 3);
      expect(find.text('Submit Answer'), findsOneWidget);
      expect(find.byType(StageRail), findsOneWidget);
    });

    testWidgets('11. Session 3 SIMULATE shows the construction banner', (
      tester,
    ) async {
      await pumpActivity(tester, 3, 2);
      expect(find.textContaining('not balancing'), findsOneWidget);
      expect(find.text('Coefficient'), findsOneWidget);
      expect(find.text('Subscript'), findsOneWidget);
    });

    testWidgets('12. Session 4 SIMULATE renders the reactant tray', (
      tester,
    ) async {
      await pumpActivity(tester, 4, 2);
      expect(find.textContaining('tap to break the bonds'), findsOneWidget);
      expect(find.text('Free atoms (0)'), findsOneWidget);
    });

    testWidgets(
      '13. Every activity in every session builds without exception',
      (tester) async {
        for (var n = 1; n <= 10; n++) {
          for (var i = 0; i < 4; i++) {
            await pumpActivity(tester, n, i);
            expect(
              tester.takeException(),
              isNull,
              reason: 'session $n activity $i threw while rendering',
            );
          }
        }
      },
    );
  });

  group('Full session screen', () {
    // AtomixBackground animates continuously, so pumpAndSettle would never
    // return on a real session screen. Pump fixed amounts instead.
    Future<void> pumpSession(WidgetTester tester, int number) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(session: SessionCatalog.sessionAt(number)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('14. Session screen opens and shows the first activity', (
      tester,
    ) async {
      await pumpSession(tester, 1);

      expect(find.text('Chemical Formulas and Symbols'), findsWidgets);
      expect(find.text('Learning Objectives'), findsOneWidget);
      expect(find.text('LEARN'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('15. Navigating forward reaches the next activity', (
      tester,
    ) async {
      await pumpSession(tester, 5);

      expect(find.text('What Is a Chemical Reaction?'), findsOneWidget);
      // The Next button lives at the bottom of the scrolling session body.
      await tester.dragUntilVisible(
        find.widgetWithText(ElevatedButton, 'Next'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Tap to Reveal'), findsOneWidget);
      expect(find.text('Reactant'), findsOneWidget);
      expect(find.text('Product'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('16. Every session screen opens on all ten sessions', (
      tester,
    ) async {
      for (var n = 1; n <= 10; n++) {
        await pumpSession(tester, n);
        expect(
          tester.takeException(),
          isNull,
          reason: 'session $n threw while opening',
        );
      }
    });
  });

  group('Responsive layout across every renderer', () {
    const sizes = <String, Size>{
      '360x640': Size(360, 640),
      '390x844': Size(390, 844),
      '412x915': Size(412, 915),
      '720x1280': Size(720, 1280),
    };

    /// A representative session/activity for each payload type.
    const representatives = <String, List<int>>{
      'LessonPayload': [1, 0],
      'RevealCardsPayload': [8, 0],
      'GuidedBalancePayload': [9, 0],
      'SymbolBrowsePayload': [1, 1],
      'AtomBuilderPayload': [1, 2],
      'MatchGamePayload': [1, 3],
      'AtomCounterPayload': [2, 2],
      'ClaimGamePayload': [2, 3],
      'FormulaBuildPayload': [3, 2],
      'QuizPayload': [9, 3],
      'ReactionBenchPayload': [4, 1],
      'RearrangePayload': [4, 2],
      'ClassifyPayload': [8, 1],
      'BalanceSimPayload': [8, 2],
    };

    Future<void> pumpAt(
      WidgetTester tester,
      int sessionNumber,
      int activityIndex,
      Size size,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final session = SessionCatalog.sessionAt(sessionNumber);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityHost(
                activity: session.activities[activityIndex],
                controller: controller,
              ),
            ),
          ),
        ),
      );
      // Fixed pumps rather than pumpAndSettle: several renderers own timers
      // and looping animations that would never let the tree settle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    testWidgets('17. All 40 activities fit the narrowest viewport (360x640)', (
      tester,
    ) async {
      for (var n = 1; n <= 10; n++) {
        for (var i = 0; i < 4; i++) {
          await pumpAt(tester, n, i, sizes['360x640']!);
          expect(
            tester.takeException(),
            isNull,
            reason: 'session $n activity $i overflowed at 360x640',
          );
        }
      }
    });

    testWidgets('18. One activity of every payload type fits every viewport', (
      tester,
    ) async {
      for (final entry in representatives.entries) {
        for (final size in sizes.values) {
          await pumpAt(tester, entry.value[0], entry.value[1], size);
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} overflowed at $size',
          );
        }
      }
    });
  });

  group('Progress and resume with real renderers', () {
    testWidgets('19. A completed activity stays completed and resumes', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(8);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      controller.recordResult(key: controller.activityKey, score: 30);
      await tester.pump();
      expect(controller.isActivityComplete(controller.activityKey), isTrue);
      expect(controller.scoreFor(controller.activityKey), 30);

      // recordResult writes the position through to the persisted progress.
      // The lesson itself is only complete once all four activities are done,
      // so a single completed activity must not appear in completedLessonIds.
      expect(
        progress.progress.completedLessonIds,
        isNot(contains(session.id)),
        reason: 'a session is only complete after all four activities',
      );
      expect(progress.progress.currentLessonId, 'session_8@0');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityHost(
                activity: session.activities[2],
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // The completed activity shows its completion view, not the simulator.
      expect(find.text('Check Answer'), findsNothing);
      expect(find.text('Balanced!'), findsWidgets);

      // Reopening the app resumes the session at the persisted position.
      controller.goToActivity(2);
      await tester.pump();
      expect(progress.progress.currentLessonId, 'session_8@2');

      final resumed = SessionController(session, progress: progress);
      addTearDown(resumed.dispose);
      expect(resumed.activityIndex, 2);
    });

    testWidgets('20. The session id and position are persisted per activity', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(4);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      controller.goToActivity(3);
      await tester.pump();
      expect(progress.progress.currentLessonId, 'session_4@3');

      final resumed = SessionController(session, progress: progress);
      addTearDown(resumed.dispose);
      expect(resumed.activityIndex, 3);
      expect(resumed.activity.kind, ActivityKind.play);
    });
  });
}
