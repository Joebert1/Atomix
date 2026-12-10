import '../models/tpi_session.dart';
import 'session_01_symbols.dart';
import 'session_05_reactions.dart';
import 'session_08_balancing_simple.dart';

/// The ten Technological/Pedagogical Innovation sessions, in order.
///
/// This is the single source of truth for session content. Screens, tests and
/// progress tracking all resolve sessions through here, so no question bank is
/// ever duplicated across the app.
class SessionCatalog {
  const SessionCatalog._();

  static final List<TpiSession> _sessions = [
    session1,
    session2,
    session3,
    session4,
    session5,
    session6,
    session7,
    session8,
    session9,
    session10,
  ];

  static List<TpiSession> get sessions => List.unmodifiable(_sessions);

  static int get sessionCount => _sessions.length;

  /// Sessions in order, for the lesson list.
  static List<TpiSession> ordered() => sessions;

  static TpiSession sessionAt(int oneBasedNumber) {
    if (oneBasedNumber < 1 || oneBasedNumber > _sessions.length) {
      throw RangeError.range(oneBasedNumber, 1, _sessions.length, 'sessionAt');
    }
    return _sessions[oneBasedNumber - 1];
  }

  static TpiSession byId(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    throw ArgumentError('Unknown session id "$id"');
  }

  static TpiSession? tryById(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  /// Legacy lesson ids used by older progress records (`lesson_1` ..
  /// `lesson_7`) mapped onto the new `session_N` ids.
  static String legacyLessonIdToSessionId(String lessonId) {
    final match = RegExp(r'^lesson_(\d+)$').firstMatch(lessonId);
    if (match == null) return lessonId;
    final number = int.parse(match.group(1)!);
    if (number < 1 || number > _sessions.length) return lessonId;
    return _sessions[number - 1].id;
  }

  /// Keeps ids consistent when both legacy and new ids are present in the
  /// persisted `completedLessonIds` list.
  static String normalizeLessonId(String lessonId) =>
      legacyLessonIdToSessionId(lessonId);

  static List<String> get allSessionIds =>
      _sessions.map((s) => s.id).toList(growable: false);

  /// Every question bank in the catalog, used by the content-integrity tests to
  /// prove no bank is duplicated and every key is inside range.
  static Iterable<dynamic> get allActivities =>
      _sessions.expand((s) => s.activities);
}
