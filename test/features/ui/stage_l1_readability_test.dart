import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/constants/app_colors.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/difficulty_selector.dart';
import 'package:atomix/features/sessions/widgets/feedback_banner.dart';
import 'package:atomix/features/sessions/widgets/state_views.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Stage L1 — Visual Readability & Text Contrast QA', () {
    testWidgets(
      'FeedbackBanner info, correct and incorrect render solid surfaces and high-contrast text',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  FeedbackBanner(
                    kind: FeedbackKind.info,
                    message: 'Add a proton',
                    explanation:
                        'The number of protons decides which element you have.',
                  ),
                  FeedbackBanner(
                    kind: FeedbackKind.correct,
                    message: 'H — Hydrogen',
                    explanation:
                        'An element is defined by its proton count alone.',
                  ),
                  FeedbackBanner(
                    kind: FeedbackKind.incorrect,
                    message: 'Not quite!',
                    explanation: 'Check your numbers and try again.',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Add a proton'), findsOneWidget);
        expect(
          find.text('The number of protons decides which element you have.'),
          findsOneWidget,
        );
        expect(find.text('H — Hydrogen'), findsOneWidget);
        expect(find.text('Not quite!'), findsOneWidget);

        final infoText = tester.widget<Text>(find.text('Add a proton'));
        expect(infoText.style?.color, equals(AppColors.darkBlue));

        final correctText = tester.widget<Text>(find.text('H — Hydrogen'));
        expect(correctText.style?.color, equals(const Color(0xFF1B5E20)));

        final incorrectText = tester.widget<Text>(find.text('Not quite!'));
        expect(incorrectText.style?.color, equals(const Color(0xFFC62828)));
      },
    );

    testWidgets(
      'StatusPill renders high-contrast text on solid white background',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Row(
                children: [
                  StatusPill(label: 'Balanced', isPositive: true),
                  StatusPill(label: 'Unbalanced', isPositive: false),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final positiveText = tester.widget<Text>(find.text('Balanced'));
        expect(positiveText.style?.color, equals(const Color(0xFF1B5E20)));

        final negativeText = tester.widget<Text>(find.text('Unbalanced'));
        expect(negativeText.style?.color, equals(const Color(0xFFC62828)));
      },
    );

    testWidgets(
      'DifficultySelector renders with high-contrast text and solid surfaces',
      (tester) async {
        String selected = 'easy';
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return MaterialApp(
                home: Scaffold(
                  body: DifficultySelector(
                    selectedId: selected,
                    onSelected: (id) => setState(() => selected = id),
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Select Difficulty Level'), findsOneWidget);
        expect(find.text('Easy'), findsOneWidget);
        expect(find.text('Medium'), findsOneWidget);
        expect(find.text('Hard'), findsOneWidget);

        final bannerText = tester.widget<Text>(
          find.text('Select Difficulty Level'),
        );
        expect(bannerText.style?.color, equals(AppColors.darkBlue));

        // Unselected "Medium" has dark textPrimary
        final mediumText = tester.widget<Text>(find.text('Medium'));
        expect(mediumText.style?.color, equals(AppColors.textPrimary));
      },
    );

    testWidgets(
      'StateViews (SuccessView, DisabledHint, EmptyStateView) render with opaque surfaces and high-contrast text',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  SuccessView(
                    title: 'Challenge Complete!',
                    message: 'You have mastered this concept.',
                  ),
                  DisabledHint(
                    message: 'Locked until previous step is finished.',
                  ),
                  EmptyStateView(
                    title: 'No elements',
                    message: 'Nothing to display yet.',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final successTitle = tester.widget<Text>(
          find.text('Challenge Complete!'),
        );
        expect(successTitle.style?.color, equals(const Color(0xFF1B5E20)));

        final hintText = tester.widget<Text>(
          find.text('Locked until previous step is finished.'),
        );
        expect(hintText.style?.color, equals(AppColors.textPrimary));

        final emptyTitle = tester.widget<Text>(find.text('No elements'));
        expect(emptyTitle.style?.color, equals(AppColors.textPrimary));
      },
    );

    testWidgets(
      'Session 1 SIMULATE (AtomBuilderView) renders Particle Bins and Nucleus with high contrast and without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final s = SessionCatalog.sessionAt(1);
        final controller = SessionController(s, progress: progress);
        addTearDown(controller.dispose);

        // Activity 2 is SIMULATE (AtomBuilderView)
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ActivityHost(
                  activity: s.activities[2],
                  controller: controller,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Protons'), findsOneWidget);
        expect(find.text('Neutrons'), findsOneWidget);
        expect(find.text('Electrons'), findsOneWidget);
        expect(find.text('Add a proton'), findsOneWidget);

        final protonsLabel = tester.widget<Text>(find.text('Protons'));
        expect(protonsLabel.style?.color, equals(AppColors.textPrimary));

        final neutronsLabel = tester.widget<Text>(find.text('Neutrons'));
        expect(neutronsLabel.style?.color, equals(AppColors.textPrimary));

        final electronsLabel = tester.widget<Text>(find.text('Electrons'));
        expect(electronsLabel.style?.color, equals(AppColors.textPrimary));
      },
    );

    for (final width in [360.0, 390.0, 412.0]) {
      testWidgets('SessionScreen renders without overflow on width $width', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final s = SessionCatalog.sessionAt(1);
        await tester.pumpWidget(MaterialApp(home: SessionScreen(session: s)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text(s.title), findsOneWidget);

        // Scroll to reveal guiding questions card
        await tester.scrollUntilVisible(
          find.text('Session Check & Guiding Questions'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Session Check & Guiding Questions'), findsOneWidget);

        // Scroll to reveal navigation Next button
        await tester.scrollUntilVisible(
          find.text('Next'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
        await tester.pump();
        expect(find.text('Next'), findsOneWidget);

        // Advance to second activity so "Back" button is visible
        await tester.tap(find.text('Next'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Scroll to reveal navigation Back button
        await tester.scrollUntilVisible(
          find.text('Back'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
        await tester.pump();
        expect(find.text('Back'), findsOneWidget);

        expect(tester.takeException(), isNull);
      });
    }
  });
}
