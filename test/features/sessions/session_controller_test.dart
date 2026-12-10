import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/tpi_session.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/session_progress_rail.dart';

void main() {
  late ProgressRepository repository;
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = ProgressRepository(LocalProgressStorage());
    progress = ProgressController.instance;
    progress.init(repository);
    await Future<void>.delayed(const Duration(milliseconds: 30));
  });

  group('Session navigation', () {
    test('1. A new controller starts on LEARN', () {
      final controller = SessionController(
        SessionCatalog.sessionAt(1),
        progress: progress,
      );
      expect(controller.activityIndex, 0);
      expect(controller.activity.kind, ActivityKind.learn);
      expect(controller.isFirstActivity, isTrue);
      expect(controller.isLastActivity, isFalse);
      controller.dispose();
    });

    test('2. next/previous walk the four activities in order', () {
      final controller = SessionController(
        SessionCatalog.sessionAt(6),
        progress: progress,
      );

      controller.next();
      expect(controller.activity.kind, ActivityKind.explore);
      controller.next();
      expect(controller.activity.kind, ActivityKind.simulate);
      controller.next();
      expect(controller.activity.kind, ActivityKind.play);
      expect(controller.isLastActivity, isTrue);

      // Cannot run past the end.
      controller.next();
      expect(controller.activityIndex, 3);

      controller.previous();
      expect(controller.activity.kind, ActivityKind.simulate);
      controller.previous();
      controller.previous();
      expect(controller.activityIndex, 0);

      // Cannot run before the start.
      controller.previous();
      expect(controller.activityIndex, 0);
      controller.dispose();
    });

    test('3. goToActivity clamps out-of-range indices', () {
      final controller = SessionController(
        SessionCatalog.sessionAt(3),
        progress: progress,
      );
      controller.goToActivity(99);
      expect(controller.activityIndex, 3);
      controller.goToActivity(-5);
      expect(controller.activityIndex, 0);
      controller.dispose();
    });

    test('4. Listeners fire when the step changes', () {
      final controller = SessionController(
        SessionCatalog.sessionAt(2),
        progress: progress,
      );
      var notifications = 0;
      controller.addListener(() => notifications += 1);

      controller.next();
      expect(notifications, 1);

      // Selecting the same step must not notify.
      controller.goToActivity(1);
      expect(notifications, 1);
      controller.dispose();
    });
  });

  group('Completion and scoring', () {
    test('5. Recording a result marks the activity complete', () {
      final session = SessionCatalog.sessionAt(5);
      final controller = SessionController(session, progress: progress);

      expect(controller.isSessionComplete, isFalse);
      controller.recordResult(key: controller.activityKey, score: 40);
      expect(controller.isActivityComplete('activity_0'), isTrue);
      expect(controller.scoreFor('activity_0'), 40);
      expect(controller.totalScore, 40);
      expect(controller.isSessionComplete, isFalse);
      controller.dispose();
    });

    test('6. Completing all four activities finishes the session and awards '
        'the lesson', () async {
      final session = SessionCatalog.sessionAt(8);
      final controller = SessionController(session, progress: progress);

      for (var i = 0; i < 4; i++) {
        controller.goToActivity(i);
        controller.markActivityComplete();
      }

      expect(controller.completedActivityCount, 4);
      expect(controller.isSessionComplete, isTrue);
      expect(controller.progressFraction, 1.0);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(progress.progress.completedLessonIds, contains(session.id));
      controller.dispose();
    });

    test('7. Session progress fraction advances with the step', () {
      final controller = SessionController(
        SessionCatalog.sessionAt(4),
        progress: progress,
      );
      // Nothing done, still on the first step.
      expect(controller.progressFraction, 0.0);

      // Formula: (completed + step/4) / 4, clamped to 1.0.
      controller.markActivityComplete();
      expect(controller.progressFraction, closeTo(0.25, 0.001));
      controller.goToActivity(1);
      expect(controller.progressFraction, closeTo(0.3125, 0.001));
      controller.goToActivity(2);
      expect(controller.progressFraction, closeTo(0.375, 0.001));
      controller.goToActivity(3);
      expect(controller.progressFraction, closeTo(0.4375, 0.001));
      controller.dispose();
    });

    test('7b. Progress fraction never exceeds 1.0', () {
      final session = SessionCatalog.sessionAt(2);
      final controller = SessionController(session, progress: progress);
      for (var i = 0; i < 4; i++) {
        controller.goToActivity(i);
        controller.markActivityComplete();
      }
      // Sitting on the last, already-completed step used to overflow to 1.1875.
      expect(controller.progressFraction, 1.0);
      controller.dispose();
    });
  });

  group('Resumption', () {
    test('8. The current position is persisted as sessionId@index', () async {
      final controller = SessionController(
        SessionCatalog.sessionAt(7),
        progress: progress,
      );
      controller.goToActivity(2);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(progress.progress.currentLessonId, 'session_7@2');
      expect(progress.currentLessonId, 'session_7@2');
      controller.dispose();
    });

    test('9. A new controller resumes at the saved activity', () {
      progress.setCurrentLesson('session_9@2');
      final controller = SessionController(
        SessionCatalog.sessionAt(9),
        progress: progress,
      );
      expect(controller.activityIndex, 2);
      expect(controller.activity.kind, ActivityKind.simulate);
      controller.dispose();
    });

    test('10. A different session id starts at LEARN', () {
      progress.setCurrentLesson('session_2@3');
      final controller = SessionController(
        SessionCatalog.sessionAt(5),
        progress: progress,
      );
      expect(controller.activityIndex, 0);
      controller.dispose();
    });

    test('11. A plain session id with no index starts at LEARN', () {
      progress.setCurrentLesson('session_4');
      final controller = SessionController(
        SessionCatalog.sessionAt(4),
        progress: progress,
      );
      expect(controller.activityIndex, 0);
      controller.dispose();
    });

    test('12. Garbage in currentLessonId does not break the controller', () {
      progress.setCurrentLesson('session_3@notanumber');
      final a = SessionController(
        SessionCatalog.sessionAt(3),
        progress: progress,
      );
      expect(a.activityIndex, 0);
      a.dispose();

      progress.setCurrentLesson('session_3@99');
      final b = SessionController(
        SessionCatalog.sessionAt(3),
        progress: progress,
      );
      expect(b.activityIndex, 0);
      b.dispose();
    });

    test('13. Resumption survives closing and reopening the app', () async {
      final first = SessionController(
        SessionCatalog.sessionAt(6),
        progress: progress,
      );
      first.goToActivity(3);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      first.dispose();

      // Simulate a restart: reload from storage into a fresh controller.
      final reloaded = await repository.loadProgress();
      expect(reloaded.currentLessonId, 'session_6@3');

      progress.setCurrentLesson(reloaded.currentLessonId);
      final second = SessionController(
        SessionCatalog.sessionAt(6),
        progress: progress,
      );
      expect(second.activityIndex, 3);
      expect(second.activity.kind, ActivityKind.play);
      second.dispose();
    });

    test('14. Progress setCurrentLesson is persisted', () async {
      progress.setCurrentLesson('session_5@1');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final loaded = await repository.loadProgress();
      expect(loaded.currentLessonId, 'session_5@1');
    });
  });

  group('SessionProgressView helpers', () {
    test('15. Completion accepts both new and legacy lesson ids', () {
      final session = SessionCatalog.sessionAt(3);
      expect(SessionProgressView.isCompleted(['session_3'], session), isTrue);
      expect(SessionProgressView.isCompleted(['lesson_3'], session), isTrue);
      expect(SessionProgressView.isCompleted(['session_2'], session), isFalse);
    });

    test('16. completedCount counts across all ten sessions', () {
      expect(SessionProgressView.completedCount(const []), 0);
      expect(SessionProgressView.completedCount(['session_1', 'lesson_2']), 2);
      expect(
        SessionProgressView.completedCount(SessionCatalog.allSessionIds),
        10,
      );
    });

    test('17. nextIncomplete returns the first unfinished session', () {
      expect(SessionProgressView.nextIncomplete(const [])?.number, 1);
      expect(
        SessionProgressView.nextIncomplete(['session_1', 'session_2'])?.number,
        3,
      );
      expect(
        SessionProgressView.nextIncomplete(SessionCatalog.allSessionIds),
        isNull,
      );
    });

    test('18. currentSessionFrom strips the position suffix', () {
      expect(SessionProgressView.currentSessionFrom('session_6@2')?.number, 6);
      expect(SessionProgressView.currentSessionFrom('session_6')?.number, 6);
      // A legacy id still resolves to the right session.
      expect(SessionProgressView.currentSessionFrom('lesson_6@1')?.number, 6);
      expect(SessionProgressView.currentSessionFrom(null), isNull);
      expect(SessionProgressView.currentSessionFrom(''), isNull);
      expect(SessionProgressView.currentSessionFrom('nonsense'), isNull);
    });

    test('19. The rail key helper matches the controller key', () {
      final controller = SessionController(
        SessionCatalog.sessionAt(1),
        progress: progress,
      );
      expect(
        controller.activityKey,
        SessionRailKeys.keyFor(controller.activityIndex),
      );
      controller.dispose();
    });

    test('20. Every session exposes a reachable activity key sequence', () {
      for (var n = 1; n <= 10; n++) {
        final TpiSession session = SessionCatalog.sessionAt(n);
        final controller = SessionController(session, progress: progress);
        for (var i = 0; i < 4; i++) {
          controller.goToActivity(i);
          expect(controller.activityKey, 'activity_$i');
          expect(controller.activity, session.activities[i]);
        }
        controller.dispose();
      }
    });
  });
}
