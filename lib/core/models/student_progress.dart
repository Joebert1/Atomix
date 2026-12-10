import 'dart:convert';

class StudentProgress {
  final int totalPoints;
  final int totalStars;
  final int overallMastery; // 0 to 100
  final DateTime lastActivity;
  final String currentLessonId;
  final List<String> completedLessonIds;
  final int practiceQuestionsCompleted;
  final int quizBestScore; // 0 to 100
  final int quizAttempts;
  final int balanceGameChallengesCompleted;
  final int miniGamesCompleted;

  StudentProgress({
    this.totalPoints = 0,
    this.totalStars = 0,
    this.overallMastery = 0,
    DateTime? lastActivity,
    this.currentLessonId = 'lesson_1',
    this.completedLessonIds = const [],
    this.practiceQuestionsCompleted = 0,
    this.quizBestScore = 0,
    this.quizAttempts = 0,
    this.balanceGameChallengesCompleted = 0,
    this.miniGamesCompleted = 0,
  }) : lastActivity = lastActivity ?? DateTime(2020);

  StudentProgress copyWith({
    int? totalPoints,
    int? totalStars,
    int? overallMastery,
    DateTime? lastActivity,
    String? currentLessonId,
    List<String>? completedLessonIds,
    int? practiceQuestionsCompleted,
    int? quizBestScore,
    int? quizAttempts,
    int? balanceGameChallengesCompleted,
    int? miniGamesCompleted,
  }) {
    return StudentProgress(
      totalPoints: totalPoints ?? this.totalPoints,
      totalStars: totalStars ?? this.totalStars,
      overallMastery: overallMastery ?? this.overallMastery,
      lastActivity: lastActivity ?? this.lastActivity,
      currentLessonId: currentLessonId ?? this.currentLessonId,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      practiceQuestionsCompleted:
          practiceQuestionsCompleted ?? this.practiceQuestionsCompleted,
      quizBestScore: quizBestScore ?? this.quizBestScore,
      quizAttempts: quizAttempts ?? this.quizAttempts,
      balanceGameChallengesCompleted:
          balanceGameChallengesCompleted ?? this.balanceGameChallengesCompleted,
      miniGamesCompleted: miniGamesCompleted ?? this.miniGamesCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalPoints': totalPoints,
      'totalStars': totalStars,
      'overallMastery': overallMastery,
      'lastActivity': lastActivity.millisecondsSinceEpoch,
      'currentLessonId': currentLessonId,
      'completedLessonIds': completedLessonIds,
      'practiceQuestionsCompleted': practiceQuestionsCompleted,
      'quizBestScore': quizBestScore,
      'quizAttempts': quizAttempts,
      'balanceGameChallengesCompleted': balanceGameChallengesCompleted,
      'miniGamesCompleted': miniGamesCompleted,
    };
  }

  factory StudentProgress.fromMap(Map<String, dynamic> map) {
    return StudentProgress(
      totalPoints: map['totalPoints'] as int? ?? 0,
      totalStars: map['totalStars'] as int? ?? 0,
      overallMastery: map['overallMastery'] as int? ?? 0,
      lastActivity: map['lastActivity'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastActivity'] as int)
          : null,
      currentLessonId: map['currentLessonId'] as String? ?? 'lesson_1',
      completedLessonIds: List<String>.from(map['completedLessonIds'] ?? []),
      practiceQuestionsCompleted:
          map['practiceQuestionsCompleted'] as int? ?? 0,
      quizBestScore: map['quizBestScore'] as int? ?? 0,
      quizAttempts: map['quizAttempts'] as int? ?? 0,
      balanceGameChallengesCompleted:
          map['balanceGameChallengesCompleted'] as int? ?? 0,
      miniGamesCompleted: map['miniGamesCompleted'] as int? ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory StudentProgress.fromJson(String source) =>
      StudentProgress.fromMap(json.decode(source));
}
