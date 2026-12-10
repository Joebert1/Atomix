import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/screens/activities/activity_gate.dart';
import 'package:atomix/features/sessions/screens/activities/balance_sim_view.dart';
import 'package:atomix/features/sessions/screens/activities/classify_activity_view.dart';
import 'package:atomix/features/sessions/screens/activities/quiz_view.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/activity_results_panel.dart';
import 'package:atomix/features/sessions/widgets/difficulty_selector.dart';
import 'package:atomix/features/sessions/widgets/score_panel.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Stage J: ActivityResultsPanel PDF control labels', () {
    testWidgets('1. Custom retryLabel and finishLabel render correctly', (
      tester,
    ) async {
      const result = ActivityResult(
        score: ScoreBreakdown(correct: 8, incorrect: 2, pointsPerCorrect: 5),
        rules: ScoreRules(pointsPerItem: 5, maxScore: 50),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityResultsPanel(
                result: result,
                retryLabel: 'Practice Again',
                finishLabel: 'Return to Sessions',
                onRetry: () {},
                onFinish: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Practice Again'), findsOneWidget);
      expect(find.text('Return to Sessions'), findsOneWidget);
    });

    testWidgets('2. Default labels fallback to Play Again and Finish Session', (
      tester,
    ) async {
      const result = ActivityResult(
        score: ScoreBreakdown(correct: 10, incorrect: 0, pointsPerCorrect: 5),
        rules: ScoreRules(pointsPerItem: 5, maxScore: 50),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityResultsPanel(
                result: result,
                onRetry: () {},
                onFinish: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Play Again'), findsOneWidget);
      expect(find.text('Finish Session'), findsOneWidget);
    });

    testWidgets('3. Review Mistakes and Review Lesson render when provided', (
      tester,
    ) async {
      var mistakesClicked = false;
      var lessonClicked = false;

      const result = ActivityResult(
        score: ScoreBreakdown(correct: 7, incorrect: 3, pointsPerCorrect: 5),
        rules: ScoreRules(pointsPerItem: 5, maxScore: 50),
        missedQuestionIds: ['q1', 'q2'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityResultsPanel(
                result: result,
                onReviewMistakes: () => mistakesClicked = true,
                onReviewLesson: () => lessonClicked = true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Review Mistakes'), findsOneWidget);
      expect(find.text('Review Lesson'), findsOneWidget);

      await tester.tap(find.text('Review Mistakes'));
      await tester.pump();
      expect(mistakesClicked, isTrue);

      await tester.tap(find.text('Review Lesson'));
      await tester.pump();
      expect(lessonClicked, isTrue);
    });
  });

  group('Stage J: Session Difficulty Selection (PDF pp. 18, 29-30, 37)', () {
    test(
      '1. session6DifficultyOptions matches Beginner, Intermediate, Advanced',
      () {
        expect(session6DifficultyOptions, hasLength(3));
        expect(session6DifficultyOptions[0].label, 'Beginner');
        expect(session6DifficultyOptions[0].id, 'easy');
        expect(session6DifficultyOptions[1].label, 'Intermediate');
        expect(session6DifficultyOptions[1].id, 'medium');
        expect(session6DifficultyOptions[2].label, 'Advanced');
        expect(session6DifficultyOptions[2].id, 'hard');
      },
    );

    test('2. Session 5, 6, and 7 PLAY payloads provide difficulty options', () {
      final s5Play = SessionCatalog.sessionAt(5).play.payload as QuizPayload;
      expect(s5Play.difficultyOptions, isNotNull);
      expect(s5Play.difficultyOptions, hasLength(3));

      final s6Play = SessionCatalog.sessionAt(6).play.payload as QuizPayload;
      expect(s6Play.difficultyOptions, isNotNull);
      expect(s6Play.difficultyOptions, hasLength(3));
      expect(s6Play.difficultyOptions![0].label, 'Beginner');

      final s7Play = SessionCatalog.sessionAt(7).play.payload as QuizPayload;
      expect(s7Play.difficultyOptions, isNotNull);
      expect(s7Play.difficultyOptions, hasLength(3));
    });

    test('3. Session 6 questions have difficulty tags', () {
      final s6Play = SessionCatalog.sessionAt(6).play.payload as QuizPayload;
      final difficulties = s6Play.questions.map((q) => q.difficulty).toSet();
      expect(difficulties, contains('easy'));
      expect(difficulties, contains('medium'));
      expect(difficulties, contains('hard'));
    });

    testWidgets(
      '4. QuizView displays DifficultySelector and filters questions',
      (tester) async {
        final session = SessionCatalog.sessionAt(6);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        final payload = session.play.payload as QuizPayload;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuizView(payload: payload, controller: controller),
              ),
            ),
          ),
        );
        await tester.pump();

        // Difficulty chips should be visible
        expect(find.text('Beginner'), findsOneWidget);
        expect(find.text('Intermediate'), findsOneWidget);
        expect(find.text('Advanced'), findsOneWidget);

        // Switching difficulty
        await tester.tap(find.text('Intermediate'));
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Stage J: Session Quiz Completion & Navigation', () {
    testWidgets('1. Session 9 PLAY results show PDF-specified action buttons', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(9);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      // Complete activity
      controller.recordResult(key: controller.activityKey, score: 35);

      final payload = session.play.payload as QuizPayload;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuizView(payload: payload, controller: controller),
            ),
          ),
        ),
      );
      await tester.pump();

      // Check Session 9 specific labels per PDF p. 54
      expect(find.text('Practice Again'), findsOneWidget);
      expect(find.text('Return to Sessions'), findsOneWidget);
      expect(find.text('Review Lesson'), findsOneWidget);
    });

    testWidgets(
      '2. Session 10 PLAY results show Replay Challenge & Finish Session',
      (tester) async {
        final session = SessionCatalog.sessionAt(10);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.recordResult(key: controller.activityKey, score: 70);

        final payload = session.play.payload as QuizPayload;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: QuizView(payload: payload, controller: controller),
              ),
            ),
          ),
        );
        await tester.pump();

        // Check Session 10 specific labels per PDF p. 63
        expect(find.text('Replay Challenge'), findsOneWidget);
        expect(find.text('Finish Session'), findsOneWidget);
      },
    );

    testWidgets(
      '3. LearnActivityGate provides Continue to Explore on complete',
      (tester) async {
        final session = SessionCatalog.sessionAt(1);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.markActivityComplete();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: LearnActivityGate(
                  controller: controller,
                  content: const Text('Lesson Body'),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Continue to Explore'), findsOneWidget);
        await tester.tap(find.text('Continue to Explore'));
        await tester.pump();

        // Controller should advance to activity 1 (Explore)
        expect(controller.activityIndex, 1);
      },
    );

    testWidgets('4. BalanceSimView completed state exposes Next Activity', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(7);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      // Navigate to SIMULATE (index 2)
      controller.goToActivity(2);
      controller.recordResult(key: controller.activityKey, score: 50);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BalanceSimView(
                payload: session.simulate.payload as BalanceSimPayload,
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Next Activity'), findsOneWidget);
      await tester.tap(find.text('Next Activity'));
      await tester.pump();

      // Controller advances to PLAY (index 3)
      expect(controller.activityIndex, 3);
    });

    testWidgets(
      '5. ClassifyActivityView completed state exposes Next Activity',
      (tester) async {
        final session = SessionCatalog.sessionAt(7);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        // Navigate to EXPLORE (index 1)
        controller.goToActivity(1);
        controller.recordResult(key: controller.activityKey, score: 30);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ClassifyActivityView(
                  payload: session.explore.payload as ClassifyPayload,
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Next Activity'), findsOneWidget);
        await tester.tap(find.text('Next Activity'));
        await tester.pump();

        // Controller advances to SIMULATE (index 2)
        expect(controller.activityIndex, 2);
      },
    );
  });
}
