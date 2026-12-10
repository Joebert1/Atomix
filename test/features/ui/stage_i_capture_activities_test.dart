import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'stage_i_test_helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadStageIFonts();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = LocalProgressStorage();
    final repo = ProgressRepository(storage);
    ProgressController.instance.init(repo);
  });

  Future<void> renderSessionActivity(
    WidgetTester tester, {
    required int sessionNum,
    required int activityIndex,
    required String fileName,
  }) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final session = SessionCatalog.sessionAt(sessionNum);
    final controller = SessionController(session);
    controller.goToActivity(activityIndex);

    final key = GlobalKey();
    await tester.pumpWidget(
      wrapWithStageIApp(
        child: SessionScreen(session: session, controller: controller),
        boundaryKey: key,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    await captureWidgetScreenshot(tester, key, fileName, pixelRatio: 1.0);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  const activityNames = ['learn', 'explore', 'simulate', 'play'];

  for (var s = 1; s <= 10; s++) {
    for (var a = 0; a < 4; a++) {
      final actName = activityNames[a];
      final padS = s.toString().padLeft(2, '0');
      testWidgets('Capture S$s $actName', (tester) async {
        await renderSessionActivity(
          tester,
          sessionNum: s,
          activityIndex: a,
          fileName: 'session_${padS}_$actName.png',
        );
      });
    }
  }
}
