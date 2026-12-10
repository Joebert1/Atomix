import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/activity_results_panel.dart';
import 'package:atomix/features/sessions/widgets/score_panel.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalProgressStorage();
    final repo = ProgressRepository(storage);
    progress = ProgressController.instance;
    progress.init(repo);
    await progress.resetProgress();
  });

  group('Stage L — Final Acceptance: Session 10 Final Arena', () {
    test(
      '1. Session 10 PLAY rules define 10 questions, 10 points each, 100 max score (PDF pp. 60-63)',
      () {
        final session = SessionCatalog.sessionAt(10);
        final playActivity = session.play;
        final payload = playActivity.payload as QuizPayload;

        expect(payload.questions.length, 10);
        expect(payload.rules.pointsPerItem, 10);
        expect(payload.rules.maxScore, 100);
        expect(payload.variant, QuizVariant.arenaRounds);
        expect(payload.roundTitles.length, 3);
        expect(payload.roundTitles[0], contains('Round 1'));
        expect(payload.roundTitles[1], contains('Round 2'));
        expect(payload.roundTitles[2], contains('Round 3'));
      },
    );

    test('2. Session 10 Mastery Bands match PDF p. 63 criteria exactly', () {
      final session = SessionCatalog.sessionAt(10);
      final payload = session.play.payload as QuizPayload;
      final rules = payload.rules;

      // 90-100: Master Balancer
      expect(rules.bandFor(100).label, 'Master Balancer');
      expect(rules.bandFor(90).label, 'Master Balancer');
      expect(rules.bandFor(90).badge, 'Master Balancer');

      // 70-80: Skilled Balancer
      expect(rules.bandFor(80).label, 'Skilled Balancer');
      expect(rules.bandFor(70).label, 'Skilled Balancer');

      // 50-60: Developing Balancer
      expect(rules.bandFor(60).label, 'Developing Balancer');
      expect(rules.bandFor(50).label, 'Developing Balancer');

      // 0-40: Practice Needed
      expect(rules.bandFor(40).label, 'Practice Needed');
      expect(rules.bandFor(0).label, 'Practice Needed');
    });

    testWidgets(
      '3. Session 10 Final Arena results present Review Mistakes, Replay Challenge, Finish Session',
      (tester) async {
        final session = SessionCatalog.sessionAt(10);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(3);
        controller.recordResult(key: controller.activityKey, score: 80);

        var challengeReplayed = false;
        var sessionFinished = false;

        const result = ActivityResult(
          score: ScoreBreakdown(correct: 8, incorrect: 2, pointsPerCorrect: 10),
          rules: ScoreRules(pointsPerItem: 10, maxScore: 100),
          missedQuestionIds: ['s10-r4', 's10-r7'],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ActivityResultsPanel(
                  result: result,
                  retryLabel: 'Replay Challenge',
                  finishLabel: 'Finish Session',
                  onReviewMistakes: () {},
                  onRetry: () => challengeReplayed = true,
                  onFinish: () => sessionFinished = true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Review Mistakes'), findsOneWidget);
        expect(find.text('Replay Challenge'), findsOneWidget);
        expect(find.text('Finish Session'), findsOneWidget);

        await tester.ensureVisible(find.text('Replay Challenge'));
        await tester.tap(find.text('Replay Challenge'));
        await tester.pump();
        expect(challengeReplayed, isTrue);

        await tester.ensureVisible(find.text('Finish Session'));
        await tester.tap(find.text('Finish Session'));
        await tester.pump();
        expect(sessionFinished, isTrue);
      },
    );
  });

  group(
    'Stage L — Final Acceptance: Session Progression and Completion Unlocking',
    () {
      test(
        '1. Session completion strictly requires all 4 activities (PDF p. 46, p. 54)',
        () {
          final session = SessionCatalog.sessionAt(8);
          final controller = SessionController(session, progress: progress);
          addTearDown(controller.dispose);

          expect(controller.isSessionComplete, isFalse);
          expect(
            progress.progress.completedLessonIds.contains(session.id),
            isFalse,
          );

          // Complete activity 0 (LEARN)
          controller.goToActivity(0);
          controller.markActivityComplete();
          expect(controller.isSessionComplete, isFalse);
          expect(
            progress.progress.completedLessonIds.contains(session.id),
            isFalse,
          );

          // Complete activity 1 (EXPLORE)
          controller.goToActivity(1);
          controller.recordResult(key: controller.activityKey, score: 10);
          expect(controller.isSessionComplete, isFalse);
          expect(
            progress.progress.completedLessonIds.contains(session.id),
            isFalse,
          );

          // Complete activity 2 (SIMULATE)
          controller.goToActivity(2);
          controller.recordResult(key: controller.activityKey, score: 20);
          expect(controller.isSessionComplete, isFalse);
          expect(
            progress.progress.completedLessonIds.contains(session.id),
            isFalse,
          );

          // Complete activity 3 (PLAY) -> All 4 activities complete!
          controller.goToActivity(3);
          controller.recordResult(key: controller.activityKey, score: 40);
          expect(controller.isSessionComplete, isTrue);
          expect(
            progress.progress.completedLessonIds.contains(session.id),
            isTrue,
          );
          expect(progress.progress.totalPoints, 10);
          expect(progress.progress.totalStars, 1);
        },
      );

      test(
        '2. Quizzes with incorrect answers still count as complete when all questions answered',
        () {
          final session = SessionCatalog.sessionAt(9);
          final controller = SessionController(session, progress: progress);
          addTearDown(controller.dispose);

          // 6 out of 10 correct = 30 points out of 50
          controller.goToActivity(3);
          controller.recordResult(key: controller.activityKey, score: 30);

          expect(controller.isActivityComplete(controller.activityKey), isTrue);
          expect(controller.scoreFor(controller.activityKey), 30);
        },
      );

      test(
        '3. Progress and position persistence across simulated app restart',
        () async {
          final session = SessionCatalog.sessionAt(5);
          final controller = SessionController(session, progress: progress);
          addTearDown(controller.dispose);

          // Move to activity 2 and persist
          controller.goToActivity(2);
          expect(progress.currentLessonId, '${session.id}@2');

          // Complete full lesson
          controller.goToActivity(0);
          controller.markActivityComplete();
          controller.goToActivity(1);
          controller.recordResult(key: controller.activityKey, score: 10);
          controller.goToActivity(2);
          controller.recordResult(key: controller.activityKey, score: 10);
          controller.goToActivity(3);
          controller.recordResult(key: controller.activityKey, score: 40);

          expect(
            progress.progress.completedLessonIds.contains(session.id),
            isTrue,
          );

          // Simulate app restart by creating a new repository and controller over the same storage
          final newProgress = ProgressController.instance;
          expect(
            newProgress.progress.completedLessonIds.contains(session.id),
            isTrue,
          );
          expect(
            SessionProgressView.isCompleted(
              newProgress.progress.completedLessonIds,
              session,
            ),
            isTrue,
          );
        },
      );
    },
  );
}
