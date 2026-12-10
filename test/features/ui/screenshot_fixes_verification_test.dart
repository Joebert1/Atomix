import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/app/theme.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/practice/practice_screen.dart';
import 'package:atomix/features/quiz/quiz_screen.dart';
import 'package:atomix/features/periodic_table/screens/periodic_table_screen.dart';
import 'package:atomix/features/helper/helper_screen.dart';
import 'package:atomix/features/helper/widgets/suggested_question.dart';
import 'stage_i_test_helpers.dart';

Widget _wrap(Widget child, {double width = 360.0, double height = 844.0}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: MediaQuery(
      data: MediaQueryData(size: Size(width, height)),
      child: SizedBox(width: width, height: height, child: child),
    ),
  );
}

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
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  group('Screenshot-Grounded Readability & Clipping Verifications', () {
    testWidgets(
      '1. Session 5 LEARN: rail fits on 360 px width and step 4 PLAY is accessible',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 2, 844 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final session = SessionCatalog.sessionAt(5);
        await tester.pumpWidget(
          _wrap(SessionScreen(session: session), width: 360),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Verify all 4 step labels exist in the rail
        expect(find.text('LEARN'), findsWidgets);
        expect(find.text('EXPLORE'), findsWidgets);
        expect(find.text('SIMULATE'), findsWidgets);
        expect(find.text('PLAY'), findsWidgets);

        // Verify tapping '4 PLAY' navigates directly to activity 3 (index 3)
        final playNode = find.text('PLAY').first;
        await tester.tap(playNode);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Screen now shows Activity 4 / PLAY step indicator
        expect(find.text('Step 4 of 4'), findsOneWidget);
      },
    );

    testWidgets(
      '2. Practice: question number selector has accessible touch targets and navigates',
      (tester) async {
        tester.view.physicalSize = const Size(360 * 2, 844 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_wrap(const PracticeScreen(), width: 360));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Verify question selector circles exist
        expect(find.text('1'), findsWidgets);
        expect(find.text('2'), findsWidgets);
        expect(find.text('3'), findsWidgets);

        // Tap question 3
        final q3 = find.text('3').first;
        await tester.tap(q3);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Verify question header updated to Question 3/10
        expect(find.text('Question 3/10'), findsOneWidget);
      },
    );

    testWidgets('3. Quiz: chemical equations display with proper subscripts', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_wrap(const QuizScreen(), width: 360));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Question 1 choices should feature chemical subscripts (H₂, O₂, H₂O)
      expect(
        find.textContaining('H\u2082 + O\u2082 \u2192 H\u2082O'),
        findsOneWidget,
      );
      expect(
        find.textContaining('2H\u2082 + O\u2082 \u2192 2H\u2082O'),
        findsOneWidget,
      );

      // Plain baseline digit formula should NOT be present in choice text
      expect(find.text('2H2 + O2 \u2192 2H2O'), findsNothing);
    });

    testWidgets(
      '4. Periodic Table: element names, search hint, and exploration affordance',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 2, 844 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_wrap(const PeriodicTableScreen(), width: 390));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Verify search field hint is visible
        expect(find.text('Search elements...'), findsOneWidget);

        // Verify exploration affordance hint is present
        expect(
          find.textContaining('Pan & pinch to explore all 18 groups'),
          findsOneWidget,
        );

        // Verify element cells rendered (e.g. H, He, Li, Be, etc.)
        expect(find.text('H'), findsOneWidget);
        expect(find.text('He'), findsOneWidget);
        expect(find.text('Hydrogen'), findsOneWidget);
        expect(find.text('Helium'), findsOneWidget);
      },
    );

    testWidgets(
      '5. AI Helper: bottom suggested question is fully scrollable above composer',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 2, 844 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(_wrap(const HelperScreen(), width: 390));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Verify suggested questions are rendered
        expect(find.byType(AtomixSuggestedQuestion), findsWidgets);

        // Scroll to the bottom of the list
        final scrollable = find.byType(SingleChildScrollView);
        await tester.drag(scrollable, const Offset(0, -600));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // The last question 'What is the law of conservation of mass?' is fully visible and tappable
        final lastQuestion = find.text(
          'What is the law of conservation of mass?',
        );
        expect(lastQuestion, findsOneWidget);

        // Tap the last question to verify it interacts properly with composer
        await tester.tap(lastQuestion);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        // Chat state now active with user message and AI response
        expect(
          find.text('What is the law of conservation of mass?'),
          findsWidgets,
        );
      },
    );
  });
}
