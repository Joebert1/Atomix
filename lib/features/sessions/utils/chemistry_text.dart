/// Text helpers shared by every session screen.
///
/// The Chemistry Engine works in plain ASCII (`H2O`, `Fe2O3`). The lesson UI
/// needs real subscripts, so this is the single place where the two meet.
library;

const Map<String, String> _superscripts = {
  '0': '\u2070',
  '1': '\u00B9',
  '2': '\u00B2',
  '3': '\u00B3',
  '4': '\u2074',
  '5': '\u2075',
  '6': '\u2076',
  '7': '\u2077',
  '8': '\u2078',
  '9': '\u2079',
};

String superscriptDigits(String digits) =>
    digits.split('').map((d) => _superscripts[d] ?? d).join();

/// Converts `H2O` into `H\u2082O` (real Unicode subscripts).
///
/// Only digits that directly follow an element symbol are converted, so a
/// leading coefficient (`2H2O`) stays at full size while the subscripts shrink.
String prettyFormula(String raw) {
  final out = StringBuffer();
  var i = 0;
  var lastWasSymbol = false;

  while (i < raw.length) {
    final ch = raw[i];

    if (_isDigit(ch)) {
      var j = i;
      while (j < raw.length && _isDigit(raw[j])) {
        j++;
      }
      final digits = raw.substring(i, j);
      out.write(lastWasSymbol ? _toSubscripts(digits) : digits);
      i = j;
      lastWasSymbol = false;
      continue;
    }

    out.write(ch);
    // A closing parenthesis ends a group, which — like an element symbol —
    // is the thing a following subscript applies to.
    lastWasSymbol = _isLetter(ch) || ch == ')';
    i++;
  }

  return out.toString();
}

const Map<String, String> _subscriptMap = {
  '0': '\u2080',
  '1': '\u2081',
  '2': '\u2082',
  '3': '\u2083',
  '4': '\u2084',
  '5': '\u2085',
  '6': '\u2086',
  '7': '\u2087',
  '8': '\u2088',
  '9': '\u2089',
};

String _toSubscripts(String digits) =>
    digits.split('').map((d) => _subscriptMap[d] ?? d).join();

bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

bool _isLetter(String c) {
  final code = c.codeUnitAt(0);
  return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
}

/// Formats a count map as `H: 4   O: 2`, ordered so the most common atom is
/// shown first — matching how the source's own tables are laid out.
String formatAtomCounts(Map<String, int> counts, {int limit = 0}) {
  final entries = counts.entries.toList()
    ..sort((a, b) {
      final byCount = b.value.compareTo(a.value);
      return byCount != 0 ? byCount : a.key.compareTo(b.key);
    });
  final shown = limit > 0 && entries.length > limit
      ? entries.take(limit)
      : entries;
  return shown.map((e) => '${e.key}: ${e.value}').join('   ');
}

/// Largest common divisor of a list of positive integers.
int greatestCommonDivisor(List<int> values) {
  var result = values.first;
  for (final value in values.skip(1)) {
    var a = result;
    var b = value;
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    result = a;
  }
  return result;
}
