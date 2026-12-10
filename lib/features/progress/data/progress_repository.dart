import '../../../core/models/student_progress.dart';
import '../../../core/storage/progress_storage.dart';

class ProgressRepository {
  final ProgressStorage _storage;

  ProgressRepository(this._storage);

  Future<StudentProgress> loadProgress() => _storage.loadProgress();

  Future<void> saveProgress(StudentProgress progress) =>
      _storage.saveProgress(progress);

  Future<void> clearProgress() => _storage.clearProgress();
}
