import 'activity_payloads.dart';
import 'session_content.dart';

/// The four activity types the Technological/Pedagogical Innovation content
/// defines for every session.
enum ActivityKind { learn, explore, simulate, play }

extension ActivityKindLabel on ActivityKind {
  String get label => switch (this) {
    ActivityKind.learn => 'LEARN',
    ActivityKind.explore => 'EXPLORE',
    ActivityKind.simulate => 'SIMULATE',
    ActivityKind.play => 'PLAY',
  };

  String get blurb => switch (this) {
    ActivityKind.learn => 'Understand the idea',
    ActivityKind.explore => 'Investigate and discover',
    ActivityKind.simulate => 'Try it yourself',
    ActivityKind.play => 'Play and check your skills',
  };
}

/// One step of a session. [payload] is typed so the UI can pick the right
/// interactive renderer instead of inspecting strings.
class SessionActivity {
  final ActivityKind kind;

  /// Short screen title, e.g. "Atom Inspector".
  final String title;

  /// One-line instruction shown under the title.
  final String instruction;

  /// The typed content of this step. Because [ActivityPayload] is sealed, the
  /// activity host's switch is checked for exhaustiveness at compile time, so
  /// a new payload type cannot be added without giving it a real renderer.
  final ActivityPayload payload;

  /// Guiding / session-check questions printed by the source.
  final List<String> guidingQuestions;

  /// PDF page(s) this activity came from, for traceability.
  final String sourcePages;

  const SessionActivity({
    required this.kind,
    required this.title,
    required this.instruction,
    required this.payload,
    this.guidingQuestions = const [],
    this.sourcePages = '',
  });
}

/// A full Technological/Pedagogical Innovation session.
class TpiSession {
  final int number;

  /// Stable id persisted in `StudentProgress.currentLessonId` / lesson lists.
  final String id;

  /// Chunk title exactly as printed in the source.
  final String title;

  /// Short line shown on the lesson card.
  final String subtitle;

  /// Least Learned Competency this session belongs to.
  final String competency;

  /// The a/b/c learning objectives, verbatim in substance from the source.
  final List<String> objectives;

  /// Badge awarded when all four activities are completed.
  final String completionBadge;

  /// Printed or derived mastery bands for the session's PLAY activity.
  final List<MasteryBand> masteryBands;

  /// PDF page range.
  final String sourcePages;

  final List<SessionActivity> activities;

  TpiSession({
    required this.number,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.competency,
    required List<String> objectives,
    required this.completionBadge,
    required this.masteryBands,
    required this.sourcePages,
    required List<SessionActivity> activities,
  }) : objectives = List.unmodifiable(objectives),
       activities = List.unmodifiable(activities) {
    if (number < 1 || number > 10) {
      throw ArgumentError('Session number $number is out of range 1..10');
    }
    if (activities.length != 4) {
      throw ArgumentError(
        'Session $number must define exactly 4 activities '
        '(LEARN/EXPLORE/SIMULATE/PLAY), found ${activities.length}',
      );
    }
    for (var i = 0; i < 4; i++) {
      final expected = ActivityKind.values[i];
      if (activities[i].kind != expected) {
        throw ArgumentError(
          'Session $number activity ${i + 1} must be ${expected.label}, '
          'found ${activities[i].kind.label}',
        );
      }
    }
  }

  SessionActivity get learn => activities[0];
  SessionActivity get explore => activities[1];
  SessionActivity get simulate => activities[2];
  SessionActivity get play => activities[3];

  List<ActivityKind> get kinds =>
      activities.map((a) => a.kind).toList(growable: false);
}
