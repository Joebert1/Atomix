import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/core/constants/app_colors.dart';
import 'package:atomix/core/widgets/atomix_screen_header.dart';

double _channel(double c) =>
    c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) * ((c + 0.055) / 1.055);

double _luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);

/// WCAG 2.1 relative-contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Composites a translucent [foreground] over an opaque [background] the way
/// Flutter's alpha blending does, so a translucent panel can be measured
/// against whatever is actually behind it.
Color over(Color foreground, Color background) {
  final a = foreground.a;
  double mix(double f, double b) => (f * a) + (b * (1 - a));
  return Color.from(
    alpha: 1,
    red: mix(foreground.r, background.r),
    green: mix(foreground.g, background.g),
    blue: mix(foreground.b, background.b),
  );
}

String hex(Color c) =>
    '#${c.r.toInt().toRadixString(16).padLeft(2, '0')}'
            '${c.g.toInt().toRadixString(16).padLeft(2, '0')}'
            '${c.b.toInt().toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();

/// The three stops of the `AtomixBackground` gradient.
const backgroundStops = <Color>[
  Color(0xFF4FC3F7),
  Color(0xFF2196F3),
  Color(0xFF1565C0),
];

void main() {
  group('Phase 3 — screen header contrast (WCAG AA)', () {
    test('1. White title clears AA over every background stop', () {
      final panel = AtomixScreenHeader.panelColor;

      for (final stop in backgroundStops) {
        final composited = over(panel, stop);
        final ratio = contrastRatio(Colors.white, composited);

        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason:
              'white on the panel over ${hex(stop)} is ${ratio.toStringAsFixed(2)}:1',
        );
      }
    });

    test('2. The header panel is fully opaque', () {
      // An opaque panel makes the result independent of what scrolls behind it.
      expect(AtomixScreenHeader.panelColor.a, 1.0);
    });

    test('3. The pre-fix treatment would have failed, so the test bites', () {
      // White straight on the lightest gradient stop — what the header used to
      // render as before the panel was introduced.
      expect(contrastRatio(Colors.white, backgroundStops.first), lessThan(3.0));
    });

    testWidgets('4. Title and subtitle both render white on the panel', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AtomixScreenHeader(title: 'Mini Games', subtitle: 'Pick one'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        tester.widget<Text>(find.text('Mini Games')).style?.color,
        Colors.white,
      );
      expect(
        tester.widget<Text>(find.text('Pick one')).style?.color,
        Colors.white,
      );
    });
  });

  group('Phase 3 — body text on content surfaces', () {
    test('5. Primary and secondary text clear AA on the card surfaces', () {
      // Cards paint surfaceWhite at 94-96% over the gradient.
      for (final stop in backgroundStops) {
        final card = over(AppColors.surfaceWhite.withValues(alpha: 0.94), stop);

        expect(
          contrastRatio(AppColors.textPrimary, card),
          greaterThanOrEqualTo(4.5),
          reason: 'textPrimary over ${hex(card)}',
        );
        expect(
          contrastRatio(AppColors.textSecondary, card),
          greaterThanOrEqualTo(4.5),
          reason: 'textSecondary over ${hex(card)}',
        );
      }
    });
  });
}
