import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../../core/models/student_progress.dart';
import '../data/progress_repository.dart';

class ProgressController extends ChangeNotifier {
  static final ProgressController instance = ProgressController._internal();

  ProgressRepository? _repository;
  StudentProgress _progress = StudentProgress();
  bool _isLoaded = false;

  ProgressController._internal();

  void init(ProgressRepository repository) {
    _repository = repository;
    _loadProgress();
  }

  StudentProgress get progress => _progress;
  bool get isLoaded => _isLoaded;

  Future<void> _loadProgress() async {
    if (_repository != null) {
      _progress = await _repository!.loadProgress();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    _progress = _progress.copyWith(lastActivity: DateTime.now());
    if (_repository != null) {
      await _repository!.saveProgress(_progress);
    }
    notifyListeners();
  }

  Future<void> resetProgress() async {
    if (_repository != null) {
      await _repository!.clearProgress();
    }
    _progress = StudentProgress();
    _isLoaded = true;
    notifyListeners();
  }

  // Activity Recorders

  /// Records where the student currently is, so the app can resume them there.
  ///
  /// `currentLessonId` was already persisted but never read; sessions now store
  /// `"<sessionId>@<activityIndex>"` here and use it to resume.
  void setCurrentLesson(String lessonId) {
    if (_progress.currentLessonId == lessonId) return;
    _progress = _progress.copyWith(currentLessonId: lessonId);
    _saveProgress();
  }

  String get currentLessonId => _progress.currentLessonId;

  void completeLesson(String lessonId) {
    if (_progress.completedLessonIds.contains(lessonId)) return;

    final newCompleted = List<String>.from(_progress.completedLessonIds)
      ..add(lessonId);

    // Award 10 points and 1 star per lesson
    _progress = _progress.copyWith(
      completedLessonIds: newCompleted,
      totalPoints: _progress.totalPoints + 10,
      totalStars: _progress.totalStars + 1,
    );
    _recalculateMastery();
    _saveProgress();
  }

  void completePracticeQuestions(int count) {
    _progress = _progress.copyWith(
      practiceQuestionsCompleted: _progress.practiceQuestionsCompleted + count,
      totalPoints: _progress.totalPoints + (count * 2),
    );
    _recalculateMastery();
    _saveProgress();
  }

  void updateQuizScore(int score) {
    _progress = _progress.copyWith(
      quizAttempts: _progress.quizAttempts + 1,
      quizBestScore: max(_progress.quizBestScore, score),
    );

    // Award points based on score, max 50 points, 3 stars if score > 80
    if (score > _progress.quizBestScore) {
      final pointDiff = score - _progress.quizBestScore;
      int extraStars = 0;
      if (score >= 80 && _progress.quizBestScore < 80) {
        extraStars = 3;
      } else if (score >= 60 && _progress.quizBestScore < 60) {
        extraStars = 1;
      }

      _progress = _progress.copyWith(
        totalPoints: _progress.totalPoints + (pointDiff ~/ 2),
        totalStars: _progress.totalStars + extraStars,
      );
    }

    _recalculateMastery();
    _saveProgress();
  }

  void completeBalanceGameChallenge() {
    _progress = _progress.copyWith(
      balanceGameChallengesCompleted:
          _progress.balanceGameChallengesCompleted + 1,
      totalPoints: _progress.totalPoints + 5,
    );
    if (_progress.balanceGameChallengesCompleted % 5 == 0) {
      _progress = _progress.copyWith(totalStars: _progress.totalStars + 1);
    }
    _recalculateMastery();
    _saveProgress();
  }

  void completeMiniGame() {
    _progress = _progress.copyWith(
      miniGamesCompleted: _progress.miniGamesCompleted + 1,
      totalPoints: _progress.totalPoints + 5,
    );
    if (_progress.miniGamesCompleted % 5 == 0) {
      _progress = _progress.copyWith(totalStars: _progress.totalStars + 1);
    }
    _recalculateMastery();
    _saveProgress();
  }

  void _recalculateMastery() {
    // Simple deterministic formula
    // Max 10 lessons (30%), 50 practice (20%), 100 quiz (30%), 20 games (20%)
    double lessonScore =
        min(_progress.completedLessonIds.length / 10.0, 1.0) * 30;
    double practiceScore =
        min(_progress.practiceQuestionsCompleted / 50.0, 1.0) * 20;
    double quizScore = (_progress.quizBestScore / 100.0) * 30;
    double gameScore =
        min(
          (_progress.balanceGameChallengesCompleted +
                  _progress.miniGamesCompleted) /
              20.0,
          1.0,
        ) *
        20;

    int newMastery = (lessonScore + practiceScore + quizScore + gameScore)
        .round();

    _progress = _progress.copyWith(overallMastery: min(newMastery, 100));
  }
}
