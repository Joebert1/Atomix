import '../models/chemical_element.dart';
import '../models/formula.dart';

/// Parses a chemical formula into its constituent [FormulaPart]s.
///
/// Supports:
///  - Element symbols: `O`, `Na`, `Fe`
///  - Subscripts: `H2O`, `C6H12O6`, `KClO3`
///  - Parenthesised groups (polyatomic ions), including nesting:
///    `Al2(SO4)3`, `Ca(OH)2`, `K4[Fe(CN)6]` is intentionally NOT supported
///    (square brackets are not part of the source curriculum).
///
/// A group multiplier appearing after a closing parenthesis multiplies every
/// atom collected inside that group. As with a missing element subscript, a
/// missing group multiplier means 1.
class FormulaParser {
  static final RegExp _elementRegex = RegExp(r'^([A-Z][a-z]*)(\d*)');
  static final RegExp _digitsRegex = RegExp(r'^\d+');

  static Formula parse(String formulaStr) {
    final trimmed = formulaStr.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Empty formula');
    }

    final cursor = _FormulaCursor(trimmed);
    final parts = <FormulaPart>[];

    // A formula may begin with a group, e.g. the ammonium ion (NH4)2 or the
    // polyatomic fragment (SO4)3 that Session 3 asks students to examine.
    if (cursor.startsWith('(')) {
      _parseGroup(cursor, parts);
      // Continue with whatever trails the group, e.g. (NH4)2SO4.
      _parseSequence(cursor, parts);
    } else {
      _parseSequence(cursor, parts);
    }

    // A stray ')' at top level, or any trailing junk, is invalid.
    if (!cursor.isAtEnd) {
      throw FormatException('Invalid formula format at: ${cursor.remaining}');
    }

    return Formula(trimmed, parts);
  }

  /// Reads elements until the end of input or an unmatched closing bracket.
  static void _parseSequence(_FormulaCursor cursor, List<FormulaPart> out) {
    while (!cursor.isAtEnd && !cursor.startsWith(')')) {
      final match = _elementRegex.firstMatch(cursor.remaining);
      if (match == null) {
        throw FormatException('Invalid formula format at: ${cursor.remaining}');
      }

      final symbol = match.group(1)!;
      final subscriptStr = match.group(2)!;
      final subscript = subscriptStr.isEmpty ? 1 : int.parse(subscriptStr);

      out.add(FormulaPart(ChemicalElement(symbol), subscript));
      cursor.advance(match.end);

      if (cursor.startsWith('(')) {
        _parseGroup(cursor, out);
      }
    }
  }

  /// Parses `( ... )<multiplier>` and scales every atom inside the group.
  static void _parseGroup(_FormulaCursor cursor, List<FormulaPart> out) {
    cursor.advance(1); // consume '('

    final groupStart = out.length;
    _parseSequence(cursor, out);

    if (!cursor.startsWith(')')) {
      throw FormatException(
        'Unclosed parenthesis in formula at: ${cursor.remaining}',
      );
    }
    if (out.length == groupStart) {
      throw const FormatException('Empty parenthesis group in formula');
    }

    cursor.advance(1); // consume ')'

    final digits = _digitsRegex.firstMatch(cursor.remaining);
    final multiplier = digits == null ? 1 : int.parse(digits.group(0)!);
    if (digits != null) {
      cursor.advance(digits.end);
    }

    if (multiplier == 1) return;

    for (int i = groupStart; i < out.length; i++) {
      final part = out[i];
      out[i] = FormulaPart(part.element, part.subscript * multiplier);
    }
  }
}

class _FormulaCursor {
  _FormulaCursor(this.source);

  final String source;
  int _position = 0;

  bool get isAtEnd => _position >= source.length;

  String get remaining => source.substring(_position);

  bool startsWith(String token) => source.startsWith(token, _position);

  void advance(int count) => _position += count;
}
