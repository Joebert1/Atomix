import 'package:flutter/material.dart';
import 'app/app.dart';
import 'core/audio/audio_controller.dart';
import 'core/storage/local_progress_storage.dart';
import 'features/progress/data/progress_repository.dart';
import 'features/progress/state/progress_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalProgressStorage();
  final repository = ProgressRepository(storage);
  ProgressController.instance.init(repository);

  await AudioController.instance.init();

  runApp(const AtomixApp());
}
