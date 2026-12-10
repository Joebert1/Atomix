import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF1E88E5);
  static const Color secondaryBlue = Color(0xFF6AB7FF);
  static const Color darkBlue = Color(0xFF005CB2);
  static const Color accentRed = Color(0xFFE53935);
  static const Color accentYellow = Color(0xFFFFB300);

  static const Color backgroundWhite = Color(0xFFF5F7FA);
  static const Color surfaceWhite = Colors.white;

  static const Color textPrimary = Color(0xFF263238);

  /// Darkened from `#546E7A` for WCAG AA.
  ///
  /// Captions and secondary labels are painted on `surfaceWhite` cards at 94%
  /// opacity over the `AtomixBackground` gradient. Over its lightest stop
  /// (`#4FC3F7`) that composites to roughly `#F4F4F8`, where the old value
  /// measured only 4.08:1 — below the 4.5:1 floor for body text.
  ///
  /// `#37474F` clears AA on every card/background combination the app renders.
  /// It is deliberately *not* `#455A64`, which is the carbon sphere colour in
  /// `elementColor`: reusing it would make carbon indistinguishable from the
  /// fallback colour the element palette returns for unknown symbols.
  static const Color textSecondary = Color(0xFF37474F);
  static const Color textInverse = Colors.white;

  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFB300);
  static const Color error = Color(0xFFE53935);
  static const Color disabled = Color(0xFFB0BEC5);
  static const Color divider = Color(0xFFCFD8DC);

  /// High-contrast semantic tokens for WCAG AA compliance:
  static const Color textNavy = Color(0xFF002040);
  static const Color amberText = Color(0xFFB26A00);
  static const Color disabledButtonBg = Color(0xFFCFD8DC);
  static const Color disabledButtonFg = Color(0xFF455A64);

  // Chemistry specific colors
  static const Color oxygen = Color(0xFFE53935);
  static const Color hydrogen = Color(0xFFFFFFFF);
  static const Color carbon = Color(0xFF424242);

  // ── Semantic feedback colors ──────────────────────────────────────────────
  /// High-contrast dark green for correct/balanced feedback text and icons.
  /// Used across Practice, BalanceGame, Quiz, and EquationBanner.
  static const Color successDark = Color(0xFF1B5E20);

  /// Light green fill for "correct" feedback badge backgrounds.
  static const Color successLight = Color(0xFFC8E6C9);

  /// High-contrast dark red for incorrect/unbalanced feedback text and icons.
  /// Used across Practice, BalanceGame, Quiz, and EquationBanner.
  static const Color errorDark = Color(0xFFC62828);

  /// Light red fill for "incorrect" feedback badge backgrounds.
  static const Color errorLight = Color(0xFFFFCDD2);

  // ── Section badge surface colors ─────────────────────────────────────────
  /// Light blue fill used for Reactants section badges (Practice & BalanceGame).
  static const Color reactantBg = Color(0xFFE8F1FA);

  /// Border color for Reactants section badges.
  static const Color reactantBorder = Color(0xFFB0D2F0);

  /// Icon/text color for Reactants section badges — high-contrast navy blue.
  static const Color reactantFg = Color(0xFF003E7E);

  /// Light green fill used for Products section badges.
  static const Color productBg = Color(0xFFE8F5E9);

  /// Border color for Products section badges.
  static const Color productBorder = Color(0xFFA5D6A7);

  // ── App chrome colors ─────────────────────────────────────────────────────
  /// Standard header background (navy panel) used in AppHeader when a title
  /// is displayed. References V-01, V-11, V-30, V-34 in the client PDF.
  static const Color headerNavy = Color(0xFF00325F);

  // ── Amber/gold accent colors ──────────────────────────────────────────────
  /// Used for guiding-question cards, category badges, and guidance banners.
  static const Color amberBorder = Color(0xFFD49700);

  /// Icon color inside amber-themed cards (guiding questions, hints).
  static const Color amberIcon = Color(0xFF946200);

  /// Deep amber used for text inside amber-themed containers (WCAG AA on
  /// light amber backgrounds).
  static const Color amberDeep = Color(0xFF7A5000);

  /// Pale amber fill used for guidance banners and category chips.
  static const Color amberSurface = Color(0xFFFFF9E6);
}
