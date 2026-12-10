import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/audio/audio_controller.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/screens/activities/session_one_views.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProgressController progress;
  late SessionController controller;
  late AtomBuilderPayload payload;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'soundOn': true});
    await AudioController.instance.init();
    AudioController.instance.setSound(true);
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    final session = SessionCatalog.sessionAt(1);
    controller = SessionController(session, progress: progress);
    payload = session.activities[2].payload as AtomBuilderPayload;
  });

  tearDown(() {
    AudioController.instance.onSfxPlayedForTest = null;
    controller.dispose();
  });

  Widget buildTestWidget() {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: AtomBuilderView(
              payload: payload,
              controller: controller,
            ),
          ),
        ),
      ),
    );
  }

  group('DEF-02: AtomBuilderView Stepper Interactions', () {
    testWidgets('Tapping "+" on Protons increments count and resolves element symbol', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Initial state: 0 protons, symbol is '?'
      expect(find.text('?'), findsOneWidget);
      expect(find.text('Unknown element'), findsOneWidget);

      // Tap '+' button for protons
      final addProtonBtn = find.byTooltip('Add Protons');
      expect(addProtonBtn, findsOneWidget);
      await tester.tap(addProtonBtn);
      await tester.pumpAndSettle();

      // With 1 proton: element is H (Hydrogen)
      expect(find.text('H'), findsOneWidget);
      expect(find.text('Hydrogen'), findsOneWidget);
      expect(find.textContaining('p\u207A 1'), findsOneWidget);
    });

    testWidgets('Tapping "-" on Protons decrements count back to 0 and disables "-" at 0', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final addProtonBtn = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == 'Add Protons',
      );
      final removeProtonBtn = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == 'Remove Protons',
      );

      // Initially at 0, '-' button is disabled (onPressed == null)
      final iconBtnBefore = tester.widget<IconButton>(removeProtonBtn);
      expect(iconBtnBefore.onPressed, isNull);

      // Add one proton
      await tester.tap(addProtonBtn);
      await tester.pumpAndSettle();
      expect(find.text('H'), findsOneWidget);

      // Now '-' button is enabled
      final iconBtnAfter = tester.widget<IconButton>(removeProtonBtn);
      expect(iconBtnAfter.onPressed, isNotNull);

      // Tap '-' button
      await tester.tap(removeProtonBtn);
      await tester.pumpAndSettle();

      // Back to 0
      expect(find.text('?'), findsOneWidget);
      expect(find.textContaining('p\u207A 0'), findsOneWidget);
    });

    testWidgets('Tapping "+" on Neutrons and Electrons increments count without changing element symbol', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Add 1 proton -> H
      await tester.tap(find.byTooltip('Add Protons'));
      await tester.pumpAndSettle();
      expect(find.text('H'), findsOneWidget);

      // Add 2 neutrons
      await tester.tap(find.byTooltip('Add Neutrons'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add Neutrons'));
      await tester.pumpAndSettle();

      // Add 1 electron
      await tester.tap(find.byTooltip('Add Electrons'));
      await tester.pumpAndSettle();

      // Symbol remains 'H', subatomic counts update
      expect(find.text('H'), findsOneWidget);
      expect(find.textContaining('p\u207A 1   \u2022   n\u00B0 2   \u2022   e\u207B 1'), findsOneWidget);
    });

    testWidgets('Particle count boundaries: clamped at 40 and disables "+" at 40', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final addProtonBtn = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == 'Add Protons',
      );

      // Increment protons to 40
      for (var i = 0; i < 40; i++) {
        await tester.tap(addProtonBtn);
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.textContaining('p\u207A 40'), findsOneWidget);
      final iconBtnAt40 = tester.widget<IconButton>(addProtonBtn);
      expect(iconBtnAt40.onPressed, isNull);
    });
  });

  group('DEF-02: AtomBuilderView Drag-and-Drop Interactions', () {
    testWidgets('Dragging a proton into the Nucleus increments proton count and updates symbol', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('?'), findsOneWidget);

      // Locate proton draggable (first Draggable<SubatomicParticleType>)
      final protonDraggable = find.byWidgetPredicate(
        (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.proton,
      );
      expect(protonDraggable, findsOneWidget);

      final nucleusTarget = find.byWidgetPredicate(
        (w) => w is DragTarget<SubatomicParticleType>,
      );
      expect(nucleusTarget, findsOneWidget);

      // Drag proton into nucleus
      final gesture = await tester.startGesture(tester.getCenter(protonDraggable));
      await tester.pump(const Duration(milliseconds: 50));

      // Move into nucleus target
      await gesture.moveTo(tester.getCenter(nucleusTarget));
      await tester.pump(const Duration(milliseconds: 50));

      // Hover feedback is rendered
      expect(find.text('Release to drop particle into nucleus'), findsOneWidget);

      // Release drop
      await gesture.up();
      await tester.pumpAndSettle();

      // Verify state updated
      expect(find.text('H'), findsOneWidget);
      expect(find.text('Hydrogen'), findsOneWidget);
      expect(find.textContaining('p\u207A 1'), findsOneWidget);
    });

    testWidgets('Dragging neutron and electron into Nucleus increments counts', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final neutronDraggable = find.byWidgetPredicate(
        (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.neutron,
      );
      final electronDraggable = find.byWidgetPredicate(
        (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.electron,
      );
      final nucleusTarget = find.byWidgetPredicate(
        (w) => w is DragTarget<SubatomicParticleType>,
      );

      // Drag neutron
      var gesture = await tester.startGesture(tester.getCenter(neutronDraggable));
      await gesture.moveTo(tester.getCenter(nucleusTarget));
      await gesture.up();
      await tester.pumpAndSettle();

      // Drag electron
      gesture = await tester.startGesture(tester.getCenter(electronDraggable));
      await gesture.moveTo(tester.getCenter(nucleusTarget));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.textContaining('p\u207A 0   \u2022   n\u00B0 1   \u2022   e\u207B 1'), findsOneWidget);
    });

    testWidgets('Dropping particle outside the target area does not alter state', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final protonDraggable = find.byWidgetPredicate(
        (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.proton,
      );

      // Drag off-screen / outside target
      final gesture = await tester.startGesture(tester.getCenter(protonDraggable));
      await gesture.moveTo(const Offset(5, 5));
      await gesture.up();
      await tester.pumpAndSettle();

      // State remains 0
      expect(find.text('?'), findsOneWidget);
      expect(find.textContaining('p\u207A 0'), findsOneWidget);
    });
  });

  group('DEF-02: Shared State & Fluid Dual Interaction', () {
    testWidgets('Drag-and-drop and stepper buttons seamlessly modify the exact same state', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final protonDraggable = find.byWidgetPredicate(
        (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.proton,
      );
      final nucleusTarget = find.byWidgetPredicate(
        (w) => w is DragTarget<SubatomicParticleType>,
      );
      final addProtonBtn = find.byTooltip('Add Protons');
      final removeProtonBtn = find.byTooltip('Remove Protons');

      // 1. Drag first proton -> 1 proton (H)
      var gesture = await tester.startGesture(tester.getCenter(protonDraggable));
      await gesture.moveTo(tester.getCenter(nucleusTarget));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('H'), findsOneWidget);
      expect(find.textContaining('p\u207A 1'), findsOneWidget);

      // 2. Tap '+' stepper -> 2 protons (He)
      await tester.tap(addProtonBtn);
      await tester.pumpAndSettle();
      expect(find.text('He'), findsOneWidget);
      expect(find.textContaining('p\u207A 2'), findsOneWidget);

      // 3. Tap '-' stepper -> 1 proton (H)
      await tester.tap(removeProtonBtn);
      await tester.pumpAndSettle();
      expect(find.text('H'), findsOneWidget);
      expect(find.textContaining('p\u207A 1'), findsOneWidget);

      // 4. Drag second proton -> 2 protons (He)
      gesture = await tester.startGesture(tester.getCenter(protonDraggable));
      await gesture.moveTo(tester.getCenter(nucleusTarget));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('He'), findsOneWidget);
      expect(find.textContaining('p\u207A 2'), findsOneWidget);
    });
  });

  group('DEF-03: Particle Audio Cues & Preferences', () {
    testWidgets('Tapping stepper plays SfxType.buttonTap when sound is enabled', (tester) async {
      final sfxPlayed = <SfxType>[];
      AudioController.instance.onSfxPlayedForTest = (type) => sfxPlayed.add(type);
      AudioController.instance.setSound(true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      sfxPlayed.clear();
      await tester.tap(find.byTooltip('Add Protons'));
      await tester.pumpAndSettle();

      expect(sfxPlayed, contains(SfxType.buttonTap));
    });

    testWidgets('Dropping particle plays SfxType.buttonTap when sound is enabled', (tester) async {
      final sfxPlayed = <SfxType>[];
      AudioController.instance.onSfxPlayedForTest = (type) => sfxPlayed.add(type);
      AudioController.instance.setSound(true);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final protonDraggable = find.byWidgetPredicate(
        (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.proton,
      );
      final nucleusTarget = find.byWidgetPredicate(
        (w) => w is DragTarget<SubatomicParticleType>,
      );

      sfxPlayed.clear();
      final gesture = await tester.startGesture(tester.getCenter(protonDraggable));
      await gesture.moveTo(tester.getCenter(nucleusTarget));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(sfxPlayed, contains(SfxType.buttonTap));
    });

    testWidgets('No SFX is played when sound is disabled via user preferences', (tester) async {
      final sfxPlayed = <SfxType>[];
      AudioController.instance.onSfxPlayedForTest = (type) => sfxPlayed.add(type);
      AudioController.instance.setSound(false);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      sfxPlayed.clear();

      // Stepper tap
      await tester.tap(find.byTooltip('Add Protons'));
      await tester.pumpAndSettle();
      expect(sfxPlayed, isEmpty);

      // Drag and drop
      final protonDraggable = find.byWidgetPredicate(
        (w) => w is Draggable<SubatomicParticleType> && w.data == SubatomicParticleType.proton,
      );
      final nucleusTarget = find.byWidgetPredicate(
        (w) => w is DragTarget<SubatomicParticleType>,
      );
      final gesture = await tester.startGesture(tester.getCenter(protonDraggable));
      await gesture.moveTo(tester.getCenter(nucleusTarget));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(sfxPlayed, isEmpty);
    });
  });

  group('Session 1 SIMULATE: Activity Gate & Score Flow', () {
    testWidgets('Finish button records score and transitions to completion view', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Add 1 proton to make it a valid element
      await tester.tap(find.byTooltip('Add Protons'));
      await tester.pumpAndSettle();

      final finishBtn = find.text('Finish');
      expect(finishBtn, findsOneWidget);

      await tester.tap(finishBtn);
      await tester.pumpAndSettle();

      // Shows ActivityCompleteView
      expect(find.text('Atom built'), findsOneWidget);
      expect(find.text('You assembled an atom and read its symbol.'), findsOneWidget);
      expect(controller.scoreFor(controller.activityKey), 10);
    });
  });
}
