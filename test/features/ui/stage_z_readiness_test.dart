import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/main_screen.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';

Widget _wrap(Widget child) {
  final baseTheme = AppTheme.lightTheme;
  return MaterialApp(
    theme: baseTheme,
    debugShowCheckedModeBanner: false,
    home: child,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'soundOn': true,
      'musicOn': true,
    });
    await AudioController.instance.init();
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
  });

  group('Stage Z: Physical Device Readiness & Navigation Invariants', () {
    testWidgets('MainScreen PopScope returns to Home tab when back gesture occurs from other tabs', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(_wrap(const MainScreen()));
      await tester.pump(const Duration(milliseconds: 300));

      // Initially on Home (index 0)
      expect(find.text('Explore Modules'), findsOneWidget);

      // Tap on Practice tab in bottom nav
      await tester.tap(find.byIcon(Icons.edit_note_outlined));
      await tester.pump(const Duration(milliseconds: 300));

      // We should now see Practice screen
      expect(find.text('Practice'), findsWidgets);

      // Simulate Android back gesture / system back pop
      final popScopeFinder = find.byWidgetPredicate((w) => w is PopScope);
      expect(popScopeFinder, findsOneWidget);

      final dynamic popScopeWidget = tester.widget(popScopeFinder);
      expect(popScopeWidget.canPop, isFalse);

      // Invoke pop callback
      popScopeWidget.onPopInvokedWithResult(false, null);
      await tester.pump(const Duration(milliseconds: 300));

      // Now we should be returned smoothly to Home tab
      expect(find.text('Explore Modules'), findsOneWidget);

      // On Home tab, canPop must be true so the OS can exit the app cleanly
      final dynamic homePopScope = tester.widget(popScopeFinder);
      expect(homePopScope.canPop, isTrue);
    });

    testWidgets('AudioController handles AppLifecycleState transitions safely', (tester) async {
      AudioController.instance.setMusic(true);

      // Pausing app pauses BGM
      AudioController.instance.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(AudioController.instance.musicOn, isTrue);

      // Resuming app restores state
      AudioController.instance.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(AudioController.instance.musicOn, isTrue);
    });
  });
}
