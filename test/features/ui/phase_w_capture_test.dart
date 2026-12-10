import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/activities/session_one_views.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'stage_i_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'soundOn': true});
    await AudioController.instance.init();
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
  });

  testWidgets('Phase W Visual Evidence: Capture Session 1 SIMULATE Dual Interactions', (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final session = SessionCatalog.sessionAt(1);
    final controller = SessionController(session, progress: progress);
    controller.goToActivity(2); // SIMULATE

    final key = GlobalKey();
    await tester.pumpWidget(
      wrapWithStageIApp(
        child: SessionScreen(session: session, controller: controller),
        boundaryKey: key,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Scroll down to center AtomBuilderView in the screen
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Initial State Screenshot (Dual Affordances: Draggable handles + Stepper buttons)
    await captureWidgetScreenshot(tester, key, 'phase_w_simulate_initial.png');

    // 2. Stepper Interaction: Tap '+' on Protons -> Assembles H (Hydrogen)
    final addProtons = find.byTooltip('Add Protons');
    await tester.tap(addProtons);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await captureWidgetScreenshot(tester, key, 'phase_w_simulate_stepper.png');

    // 3. Drag-and-Drop Interaction: Drag neutron over nucleus target to capture hover state
    final neutronDraggable = find.byWidgetPredicate(
      (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.neutron,
    );
    final nucleusTarget = find.byWidgetPredicate(
      (w) => w is DragTarget<SubatomicParticleType>,
    );

    final gesture = await tester.startGesture(tester.getCenter(neutronDraggable));
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.moveTo(tester.getCenter(nucleusTarget));
    await tester.pump(const Duration(milliseconds: 200));

    // Capture visual drag hover state
    await captureWidgetScreenshot(tester, key, 'phase_w_simulate_drag_hover.png');

    // Complete drop
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await captureWidgetScreenshot(tester, key, 'phase_w_simulate_dropped_result.png');

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
