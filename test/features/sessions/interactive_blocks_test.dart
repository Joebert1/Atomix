import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/screens/activities/compound_expand_view.dart';
import 'package:atomix/features/sessions/screens/activities/capitalization_comparison_view.dart';
import 'package:atomix/features/sessions/screens/activities/subscript_vs_coefficient_view.dart';

void main() {
  group('Interactive Blocks Tests', () {
    testWidgets(
      'CompoundExpandView renders, fits 360x640, unpacks groups and switches compounds',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CompoundExpandView(block: CompoundExpandBlock()),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Al\u2082(SO\u2084)\u2083'), findsWidgets);
        expect(
          find.textContaining('Constituent Atom Inventory'),
          findsOneWidget,
        );
        expect(find.text('Al: '), findsOneWidget);
        expect(find.text('S: '), findsOneWidget);
        expect(find.text('O: '), findsOneWidget);

        // Tap unpack group
        final unpackButton = find.textContaining('Unpack (SO\u2084)\u2083');
        expect(unpackButton, findsOneWidget);
        await tester.tap(unpackButton);
        await tester.pump();

        expect(find.text('Group 1: [ 1 S + 4 O ]'), findsOneWidget);
        expect(find.text('Group 2: [ 1 S + 4 O ]'), findsOneWidget);
        expect(find.text('Group 3: [ 1 S + 4 O ]'), findsOneWidget);
        expect(find.text('Pack'), findsOneWidget);

        // Switch compound to CaCO3
        final caco3Chip = find.text('CaCO\u2083');
        expect(caco3Chip, findsOneWidget);
        await tester.tap(caco3Chip);
        await tester.pump();

        expect(find.text('Calcium Carbonate'), findsOneWidget);
        expect(find.textContaining('No parentheses needed'), findsOneWidget);
        expect(find.text('Ca: '), findsOneWidget);
        expect(find.text('C: '), findsOneWidget);
        expect(find.text('O: '), findsOneWidget);
      },
    );

    testWidgets(
      'CapitalizationComparisonView renders, fits 360x640 and compares notations',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CapitalizationComparisonView(
                  block: CapitalizationComparisonBlock(),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Capitalization Rule Explorer'), findsOneWidget);
        expect(find.text('Na vs NA'), findsOneWidget);
        expect(find.text('Co vs CO'), findsOneWidget);
        expect(find.textContaining('Sodium (Natrium)'), findsOneWidget);

        // Tap NA notation
        final naNotation = find.text('NA');
        expect(naNotation, findsOneWidget);
        await tester.tap(naNotation);
        await tester.pump();

        expect(find.textContaining('Invalid Chemical Symbol'), findsOneWidget);
        expect(find.textContaining('Nitrogen'), findsOneWidget);

        // Switch to Co vs CO pair
        final coPair = find.text('Co vs CO');
        await tester.tap(coPair);
        await tester.pump();

        expect(find.textContaining('Cobalt — Single Element'), findsOneWidget);

        // Tap CO
        final coNotation = find.text('CO');
        await tester.tap(coNotation);
        await tester.pump();

        expect(
          find.textContaining('Carbon Monoxide — Compound'),
          findsOneWidget,
        );
        expect(find.textContaining('toxic gas compound'), findsOneWidget);
      },
    );

    testWidgets(
      'SubscriptVsCoefficientView renders, fits 360x640 and switches molecules',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SubscriptVsCoefficientView(
                  block: SubscriptVsCoefficientBlock(),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Subscript vs. Coefficient Tool'), findsOneWidget);
        expect(find.text('Water'), findsOneWidget);
        expect(find.text('1 Molecule'), findsOneWidget);
        expect(find.text('H: '), findsOneWidget);
        expect(find.text('O: '), findsOneWidget);

        // Switch to H2O2
        final h2o2Tab = find.text('H\u2082O\u2082');
        expect(h2o2Tab, findsOneWidget);
        await tester.tap(h2o2Tab);
        await tester.pump();

        expect(find.text('Hydrogen Peroxide'), findsOneWidget);
        expect(find.textContaining('Subscript Changed'), findsOneWidget);
        expect(find.textContaining('Do not drink!'), findsOneWidget);

        // Switch to 2H2O
        final twoH2oTab = find.text('2H\u2082O');
        expect(twoH2oTab, findsOneWidget);
        await tester.tap(twoH2oTab);
        await tester.pump();

        expect(find.text('Two Molecules of Water'), findsOneWidget);
        expect(find.text('2 Molecules'), findsOneWidget);
        expect(find.textContaining('Still pure water!'), findsOneWidget);
      },
    );
  });
}
