import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atomix/app/app.dart';

void main() {
  testWidgets('App loads and shows splash screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AtomixApp());

    // Verify that our splash screen shows the logo image.
    expect(find.byType(Image), findsOneWidget);

    // Wait for the splash screen timer and animation to finish
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1)); // allow transition
    await tester.pump(
      const Duration(seconds: 1),
    ); // allow FadeInSlide on Home screen

    // We avoid pumpAndSettle() here because AtomixBackground has an infinite ambient animation
    expect(find.text('What do you\nwant to do?'), findsOneWidget);
  });
}
