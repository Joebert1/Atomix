import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/activities/activity_gate.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/activity_results_panel.dart';
import 'package:atomix/features/sessions/widgets/molecule_balance_scale.dart';
import 'package:atomix/widgets/balance_scale.dart';
import 'package:atomix/widgets/molecule_view.dart';

/// Stage D — regression tests for defects found during the visual audit.
///
/// Both defects were found by rendering the real widgets and comparing them
/// with the reference images, and both are invisible to a "widget exists" test.
void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  Future<SessionController> pumpActivity(
    WidgetTester tester,
    int session,
    int activity, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final s = SessionCatalog.sessionAt(session);
    final controller = SessionController(s, progress: progress);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ActivityHost(
              activity: s.activities[activity],
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    return controller;
  }

  /// Reproduces `ScalePainter`'s pan centres so a test can check a cluster is
  /// actually over the pan it belongs to.
  ({Offset left, Offset right, Offset origin, Size size}) panGeometry(
    Rect scale,
  ) {
    const pivotLift = 20.0;
    const panDrop = 80.0;
    final w = scale.width;
    final h = scale.height;
    final pivot = Offset(w / 2, h / 2 - pivotLift);
    final beam = w * 0.7 < 300 ? w * 0.7 : 300.0;
    final left = Offset(pivot.dx - beam / 2, pivot.dy + panDrop);
    final right = Offset(pivot.dx + beam / 2, pivot.dy + panDrop);
    return (
      left: scale.topLeft + left,
      right: scale.topLeft + right,
      origin: scale.topLeft,
      size: Size(w, h),
    );
  }

  /// The `CustomPaint` that draws the scale is `Positioned.fill`, so its own
  /// render box *is* the scale box.
  Rect scaleRect(WidgetTester tester) {
    final box = tester.renderObject<RenderBox>(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is ScalePainter,
      ),
    );
    return box.localToGlobal(Offset.zero) & box.size;
  }

  group('D-1 pan clusters sit on their own pan', () {
    testWidgets('1. Left and right clusters are on opposite sides', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 0);

      final views = tester.widgetList<MoleculeView>(find.byType(MoleculeView));
      final boxes = views.map((v) {
        final box = tester.renderObject<RenderBox>(find.byWidget(v));
        return box.localToGlobal(Offset.zero) & box.size;
      }).toList();

      expect(boxes, hasLength(3), reason: '2H2, O2 and 2H2O');

      final leftMost = boxes.reduce(
        (a, b) => a.center.dx <= b.center.dx ? a : b,
      );
      final rightMost = boxes.reduce(
        (a, b) => a.center.dx >= b.center.dx ? a : b,
      );

      final geometry = panGeometry(scaleRect(tester));
      // The defect put both clusters at the same x; they must straddle the
      // pivot by a clear margin.
      expect(
        rightMost.center.dx - leftMost.center.dx,
        greaterThan(geometry.size.width * 0.4),
        reason: 'pan clusters must not overlap each other',
      );
      final pivotX = geometry.origin.dx + geometry.size.width / 2;
      expect(leftMost.center.dx, lessThan(pivotX));
      expect(rightMost.center.dx, greaterThan(pivotX));

      // Each cluster is centred over the pan underneath it.
      expect(
        (leftMost.center.dx - geometry.left.dx).abs(),
        lessThan(geometry.size.width * 0.2),
        reason: 'reactants must sit over the left pan',
      );
      expect(
        (rightMost.center.dx - geometry.right.dx).abs(),
        lessThan(geometry.size.width * 0.2),
        reason: 'products must sit over the right pan',
      );
    });

    testWidgets('2. A cluster never runs off the side of the scale', (
      tester,
    ) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        await pumpActivity(tester, 6, 0, size: size);
        final scale = scaleRect(tester);
        for (final box
            in tester.widgetList<MoleculeView>(find.byType(MoleculeView)).map((
              v,
            ) {
              final b = tester.renderObject<RenderBox>(find.byWidget(v));
              return b.localToGlobal(Offset.zero) & b.size;
            })) {
          expect(
            box.left,
            greaterThanOrEqualTo(scale.left - 0.5),
            reason: 'cluster left edge at $size',
          );
          expect(
            box.right,
            lessThanOrEqualTo(scale.right + 0.5),
            reason: 'cluster right edge at $size',
          );
        }
      }
    });

    testWidgets('3. A cluster stays clear of the beam', (tester) async {
      await pumpActivity(tester, 6, 0);

      final scale = scaleRect(tester);
      final beamY = scale.topLeft.dy + scale.height / 2 - 20;

      for (final box
          in tester.widgetList<MoleculeView>(find.byType(MoleculeView)).map((
            v,
          ) {
            final b = tester.renderObject<RenderBox>(find.byWidget(v));
            return b.localToGlobal(Offset.zero) & b.size;
          })) {
        expect(
          box.top,
          greaterThanOrEqualTo(beamY),
          reason: 'a cluster must rest below the beam, not cut through it',
        );
        expect(
          box.bottom,
          lessThanOrEqualTo(scale.bottom),
          reason: 'a cluster must stay inside the scale',
        );
      }
    });
  });

  group('D-2 pan captions stay legible', () {
    testWidgets('1. Captions render at a readable size, not scaled away', (
      tester,
    ) async {
      await pumpActivity(tester, 6, 0);

      final captions = tester.widgetList<Text>(find.textContaining('H atoms'));
      expect(captions, isNotEmpty, reason: 'V-11 prints atom counts');

      for (final caption in captions) {
        final text = caption.data ?? '';
        expect(
          text,
          matches(RegExp(r'\(\d+ [A-Z][a-z]?( atom)?s')),
          reason: 'caption format is V-11/V-36 verbatim',
        );
      }

      // The defect shrank these to about 7 logical pixels.
      for (final element
          in find
              .descendant(
                of: find.byType(MoleculePanCaptions),
                matching: find.byType(Text),
              )
              .evaluate()) {
        final box = element.renderObject! as RenderBox;
        expect(
          box.size.height,
          greaterThanOrEqualTo(9.0),
          reason: 'captions must stay readable, got ${box.size.height}',
        );
      }
    });

    testWidgets('2. Every caption caption is produced by the engine', (
      tester,
    ) async {
      await pumpActivity(tester, 6, 0);

      // 2H2 -> 4 H atoms, O2 -> 2 O atoms, 2H2O -> 4 H + 2 O atoms.
      expect(find.text('2H₂ (4 H atoms)'), findsOneWidget);
      expect(find.text('O₂ (2 O atoms)'), findsOneWidget);
      expect(find.text('2H₂O (4 H atoms + 2 O atoms)'), findsOneWidget);
    });
  });

  group('D-3 completion and results views fit every viewport', () {
    const sizes = <Size>[
      Size(360, 640),
      Size(390, 844),
      Size(412, 915),
      Size(720, 1280),
    ];

    testWidgets('1. A completed activity shows its results view everywhere', (
      tester,
    ) async {
      for (final size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final session = SessionCatalog.sessionAt(7);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);
        controller.recordResult(key: controller.activityKey, score: 25);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ActivityHost(
                  activity: session.activities[1],
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(tester.takeException(), isNull, reason: 'results view at $size');
        expect(
          find.byType(ActivityCompleteView),
          findsOneWidget,
          reason: 'a recorded activity must show its completion view at $size',
        );
        expect(find.text('Try again'), findsOneWidget);
      }
    });

    testWidgets('2. The retry path on a results view fits everywhere', (
      tester,
    ) async {
      for (final size in sizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final session = SessionCatalog.sessionAt(8);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);
        controller.recordResult(key: controller.activityKey, score: 25);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ActivityHost(
                  activity: session.activities[1],
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(tester.takeException(), isNull, reason: 'retry view at $size');
        expect(find.text('Try again'), findsOneWidget);
      }
    });
  });

  group('D-3b quiz results panel', () {
    testWidgets('1. A finished quiz renders its results panel everywhere', (
      tester,
    ) async {
      for (final size in const [
        Size(360, 640),
        Size(390, 844),
        Size(412, 915),
        Size(720, 1280),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final session = SessionCatalog.sessionAt(9);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);
        controller.recordResult(key: controller.activityKey, score: 25);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ActivityHost(
                  activity: session.activities[3],
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(tester.takeException(), isNull, reason: 'quiz results at $size');
        expect(
          find.byType(ActivityResultsPanel),
          findsOneWidget,
          reason: 'quiz results panel at $size',
        );
      }
    });
  });

  group('D-4 balance-scale tilt still follows the atom totals', () {
    testWidgets('1. An unbalanced equation tilts the drawn scale', (
      tester,
    ) async {
      await pumpActivity(tester, 7, 2);

      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((p) => p.painter)
          .whereType<ScalePainter>()
          .first;

      // H2 + O2 -> H2O at all-ones is 4 atoms against 3.
      expect(painter.tiltAngle, lessThan(0));
      expect(find.textContaining('not yet equal'), findsOneWidget);
    });
  });
}
