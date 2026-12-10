import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_progress.dart';
import 'progress_storage.dart';

class LocalProgressStorage implements ProgressStorage {
  static const String _key = 'atomix_student_progress';

  @override
  Future<StudentProgress> loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_key);
      if (data != null) {
        return StudentProgress.fromJson(data);
      }
    } catch (e) {
      // Fallback to default if corrupted
    }
    return StudentProgress();
  }

  @override
  Future<void> saveProgress(StudentProgress progress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, progress.toJson());
    } catch (e) {
      // Ignore write errors in simple app
    }
  }

  @override
  Future<void> clearProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (e) {
      // Ignore write errors
    }
  }
}
