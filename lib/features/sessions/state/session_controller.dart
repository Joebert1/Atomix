import 'package:flutter/foundation.dart';

import '../../progress/state/progress_controller.dart';
import '../data/session_catalog.dart';
import '../models/tpi_session.dart';
import '../../../core/audio/audio_controller.dart';

/// Drives one run through a single session: which activity is showing, what has
/// been scored, and where the student should resume.
///
/// Interactive state for an individual activity is owned by that activity's own
/// state object; this controller only records the outcome so the session as a
/// whole can be tracked and persisted.
class SessionController extends ChangeNotifier {
  SessionController(this.session, {ProgressController? progress})
    : _progressController = progress {
    final saved = _progressController?.progress.currentLessonId;
    if (saved != null) {
      _activityIndex = _resumeIndexFor(saved);
    }
  }

  final TpiSession session;
  final ProgressController? _progressController;

  int _activityIndex = 0;

  /// activityKey -> score achieved, persisted only for the running session.
  final Map<String, int> _scores = {};

  /// Activity keys the student has finished.
  final Set<String> _completed = {};

  String get activityKey => activityKeyFor(_activityIndex);

  static String activityKeyFor(int index) => 'activity_$index';

  int get activityIndex => _activityIndex;

  SessionActivity get activity => session.activities[_activityIndex];

  int get activityCount => session.activities.length;

  bool get isFirstActivity => _activityIndex == 0;

  bool get isLastActivity => _activityIndex == session.activities.length - 1;

  bool get isSessionComplete => _completed.length >= session.activities.length;

  /// 0..1 across the four activities: every finished activity counts fully and
  /// the step currently on screen counts as a partial one. Always clamped, so
  /// finishing the last activity while sitting on it reports exactly 1.0.
  double get progressFraction {
    if (session.activities.isEmpty) return 0;
    final steps = _completed.length + (_activityIndex / activityCount);
    return (steps / activityCount).clamp(0.0, 1.0);
  }

  int get completedActivityCount => _completed.length;

  bool isActivityComplete(String key) => _completed.contains(key);

  int scoreFor(String key) => _scores[key] ?? 0;

  int get totalScore => _scores.values.fold(0, (sum, v) => sum + v);

  /// Restores the activity to resume at, based on the persisted lesson id.
  ///
  /// Progress is stored as `<sessionId>@<activityIndex>`; ids without the
  /// suffix simply start at LEARN.
  int _resumeIndexFor(String savedLessonId) {
    final separator = savedLessonId.lastIndexOf('@');
    if (separator == -1) return 0;
    if (savedLessonId.substring(0, separator) != session.id) return 0;
    final index = int.tryParse(savedLessonId.substring(separator + 1));
    if (index == null || index < 0 || index >= session.activities.length) {
      return 0;
    }
    return index;
  }

  void goToActivity(int index) {
    final clamped = index.clamp(0, session.activities.length - 1);
    if (clamped == _activityIndex) return;
    _activityIndex = clamped;
    _persistPosition();
    notifyListeners();
  }

  void next() => goToActivity(_activityIndex + 1);

  void previous() => goToActivity(_activityIndex - 1);

  /// Records the outcome of the activity currently on screen.
  ///
  /// The session as a whole is only marked complete once **all four**
  /// activities are finished, which is what awards the points and star
  /// through [ProgressController.completeLesson] and what unlocks the session
  /// badge. The source is explicit about this — Session 8 (PDF page 46) and
  /// Session 9 (PDF page 54) both state that a student who completes all four
  /// activities unlocks the badge.
  ///
  /// Completing the lesson after every individual activity would award the
  /// reward three activities early and would let Continue Learning skip a
  /// session the student never finished.
  void recordResult({required String key, required int score}) {
    _scores[key] = score;
    _completed.add(key);
    _persistPosition();
    if (isSessionComplete) {
      _progressController?.completeLesson(session.id);
      AudioController.instance.playSfx(SfxType.lessonComplete);
    } else {
      AudioController.instance.playSfx(SfxType.correct);
    }
    notifyListeners();
  }

  /// Marks an activity complete without a score (used by read-only activities
  /// such as LEARN, which has no points of its own).
  void markActivityComplete() => recordResult(key: activityKey, score: 0);

  /// Forgets a recorded result so the activity can be attempted again.
  ///
  /// Retry/reset actions must clear this, otherwise [ActivityGate] keeps
  /// showing the completion view instead of the live activity.
  void clearActivity(String key) {
    _scores.remove(key);
    _completed.remove(key);
    notifyListeners();
  }

  /// Convenience for the currently displayed activity.
  void clearCurrentActivity() => clearActivity(activityKey);

  void _persistPosition() {
    _progressController?.setCurrentLesson(currentPositionId);
  }

  String get currentPositionId => '${session.id}@$_activityIndex';

  /// Clears the "@index" suffix so a session id is stored on completion.
  String get sessionId => session.id;
}

/// Session list helpers shared by the lesson list and the home screen.
class SessionProgressView {
  const SessionProgressView._();

  /// True when the session is finished, accepting both the new `session_N`
  /// id and the legacy `lesson_N` id written by older builds.
  static bool isCompleted(List<String> completedLessonIds, TpiSession session) {
    if (completedLessonIds.contains(session.id)) return true;
    return completedLessonIds.contains('lesson_${session.number}');
  }

  static int completedCount(List<String> completedLessonIds) {
    var count = 0;
    for (final session in SessionCatalog.sessions) {
      if (isCompleted(completedLessonIds, session)) count++;
    }
    return count;
  }

  /// The first session the student has not finished, used by "continue".
  static TpiSession? nextIncomplete(List<String> completedLessonIds) {
    for (final session in SessionCatalog.sessions) {
      if (!isCompleted(completedLessonIds, session)) return session;
    }
    return null;
  }

  /// The session named by the persisted `currentLessonId`, if it still exists.
  static TpiSession? currentSessionFrom(String? currentLessonId) {
    if (currentLessonId == null || currentLessonId.isEmpty) return null;
    final id = currentLessonId.split('@').first;
    return SessionCatalog.tryById(SessionCatalog.normalizeLessonId(id));
  }
}
