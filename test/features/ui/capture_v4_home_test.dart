import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/core/models/student_progress.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/home/home_screen.dart';
import 'stage_i_test_helpers.dart';

class LocalDiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final pathsToTry = [
      'D:/AtomixFlutter/build/flutter_assets/$key',
      'D:/AtomixFlutter/build/unit_test_assets/$key',
      'D:/AtomixFlutter/$key',
      if (!key.startsWith('assets/')) 'D:/AtomixFlutter/assets/$key',
      if (key.startsWith('assets/')) 'D:/AtomixFlutter/${key.replaceFirst('assets/', '')}',
    ];

    for (final p in pathsToTry) {
      final file = File(p);
      if (file.existsSync() && !FileSystemEntity.isDirectorySync(p)) {
        final bytes = await file.readAsBytes();
        return ByteData.view(bytes.buffer);
      }
    }

    try {
      return await rootBundle.load(key);
    } catch (_) {}

    throw Exception('Asset not found: $key');
  }
}

Widget _wrapHome({required Widget child, required GlobalKey key}) {
  final baseTheme = AppTheme.lightTheme;
  return DefaultAssetBundle(
    bundle: LocalDiskAssetBundle(),
    child: MaterialApp(
      theme: baseTheme.copyWith(
        textTheme: baseTheme.textTheme.apply(
          fontFamilyFallback: const ['Segoe UI Symbol', 'Roboto'],
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: RepaintBoundary(key: key, child: child),
    ),
  );
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String targetPath, {double pixelRatio = 2.0}) async {
  final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    throw StateError('RenderRepaintBoundary not found');
  }

  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Failed to encode image to PNG');
    }
    final file = File(targetPath);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(byteData.buffer.asUint8List());
    print('Captured screenshot to: $targetPath (${image.width}x${image.height})');
  });
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadStageIFonts();
  });

  testWidgets('Capture Rich Authentic Home Dashboard for V4 Presentation', (tester) async {
    // Configure iPhone 13/14/15 dimensions (390 x 844 logical pt)
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // Populate active student progress
    final progress = StudentProgress(
      totalPoints: 450,
      totalStars: 18,
      overallMastery: 35,
      currentLessonId: 'lesson_1',
      completedLessonIds: ['lesson_1'],
      practiceQuestionsCompleted: 8,
      balanceGameChallengesCompleted: 12,
    );

    SharedPreferences.setMockInitialValues({
      'atomix_student_progress': progress.toJson(),
    });

    final storage = LocalProgressStorage();
    final repo = ProgressRepository(storage);
    ProgressController.instance.init(repo);
    await tester.pump(const Duration(milliseconds: 50));

    final key = GlobalKey();
    await tester.pumpWidget(_wrapHome(child: const HomeScreen(), key: key));
    await tester.pump();
    // Allow FadeInSlide animations and HomeHero animations to settle
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));

    // Capture Top Dashboard View (Mascot + Greeting + Continue Learning + 35% Mastery + 450 Pts + 18 Stars)
    await _capture(tester, key, 'D:/ATOMIX_Lightning_Talk/assets/screen_home_v4.png', pixelRatio: 2.0);
    await _capture(tester, key, 'D:/ATOMIX_Lightning_Talk/assets/screen_home.png', pixelRatio: 2.0);
    await _capture(tester, key, 'D:/AtomixFlutter/reference/stage_i_evidence/feature_01_home_v4.png', pixelRatio: 2.0);

    // Scroll slightly down to capture the 6 modules section in full view
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -260));
    await tester.pump(const Duration(milliseconds: 300));
    await _capture(tester, key, 'D:/ATOMIX_Lightning_Talk/assets/screen_home_modules_v4.png', pixelRatio: 2.0);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
