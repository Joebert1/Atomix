import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';

void main() {
  late LocalProgressStorage storage;
  late ProgressRepository repository;
  late ProgressController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalProgressStorage();
    repository = ProgressRepository(storage);

    // We recreate the instance for isolation, but since it's a singleton,
    // we'll just re-init it.
    controller = ProgressController.instance;
    controller.init(repository);

    // Wait for async load
    await Future.delayed(const Duration(milliseconds: 50));
  });

  group('Progress Logic Tests', () {
    test('1. Default progress state', () {
      expect(controller.progress.totalPoints, 0);
      expect(controller.progress.totalStars, 0);
      expect(controller.progress.overallMastery, 0);
      expect(controller.progress.completedLessonIds, isEmpty);
    });

    test('2. Save and 3. Load progress', () async {
      controller.completeLesson('lesson_1');
      await Future.delayed(const Duration(milliseconds: 50));

      final loaded = await repository.loadProgress();
      expect(loaded.completedLessonIds, contains('lesson_1'));
    });

    test('4. Persistence after reload', () async {
      controller.completeLesson('lesson_1');
      await Future.delayed(const Duration(milliseconds: 50));

      final newStorage = LocalProgressStorage();
      final newRepository = ProgressRepository(newStorage);
      final newLoaded = await newRepository.loadProgress();
      expect(newLoaded.completedLessonIds, contains('lesson_1'));
    });

    test('5. Points calculation and 6. Stars calculation', () {
      // 1 lesson = 10 points, 1 star
      controller.completeLesson('lesson_1');
      expect(controller.progress.totalPoints, 10);
      expect(controller.progress.totalStars, 1);
    });

    test('7. Mastery calculation', () {
      controller.completeLesson('lesson_1'); // 1 lesson = 3 mastery
      expect(controller.progress.overallMastery, 3);
    });

    test('8. Lesson completion and 9. Duplicate protection', () {
      controller.completeLesson('lesson_1');
      expect(controller.progress.completedLessonIds.length, 1);

      controller.completeLesson('lesson_1'); // Duplicate
      expect(controller.progress.completedLessonIds.length, 1); // Remains 1
    });

    test('10. Practice progress', () {
      controller.completePracticeQuestions(1);
      expect(controller.progress.practiceQuestionsCompleted, 1);
      expect(controller.progress.totalPoints, 2); // 1 practice = 2 points
    });

    test('11. Quiz best score and 12. Quiz attempt tracking', () {
      controller.updateQuizScore(50);
      expect(controller.progress.quizAttempts, 1);
      expect(controller.progress.quizBestScore, 50);

      controller.updateQuizScore(40);
      expect(controller.progress.quizAttempts, 2);
      expect(controller.progress.quizBestScore, 50); // Kept best

      controller.updateQuizScore(80);
      expect(controller.progress.quizAttempts, 3);
      expect(controller.progress.quizBestScore, 80); // Updated best
    });

    test('13. Balance Game progress', () {
      controller.completeBalanceGameChallenge();
      expect(controller.progress.balanceGameChallengesCompleted, 1);
      expect(controller.progress.totalPoints, 5); // 1 game = 5 points
    });

    test('14. Mini-game progress', () {
      controller.completeMiniGame();
      expect(controller.progress.miniGamesCompleted, 1);
      expect(controller.progress.totalPoints, 5); // 1 minigame = 5 points
    });

    test('17. Reset progress', () async {
      controller.completeLesson('lesson_1');
      await controller.resetProgress();
      expect(controller.progress.totalPoints, 0);
      expect(controller.progress.completedLessonIds, isEmpty);
    });

    test('18. Invalid/missing storage data', () async {
      SharedPreferences.setMockInitialValues({
        'atomix_student_progress': 'invalid json {[',
      });
      final localStore = LocalProgressStorage();
      final p = await localStore.loadProgress();
      expect(p.totalPoints, 0); // Defaults gracefully
    });

    test('19. State restoration', () async {
      SharedPreferences.setMockInitialValues({
        'atomix_student_progress':
            '{"totalPoints":500,"totalStars":10,"overallMastery":50}',
      });
      final localStore = LocalProgressStorage();
      final p = await localStore.loadProgress();
      expect(p.totalPoints, 500);
      expect(p.totalStars, 10);
      expect(p.overallMastery, 50);
    });
  });
}
