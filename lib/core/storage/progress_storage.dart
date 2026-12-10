import '../models/student_progress.dart';

abstract class ProgressStorage {
  Future<StudentProgress> loadProgress();
  Future<void> saveProgress(StudentProgress progress);
  Future<void> clearProgress();
}
