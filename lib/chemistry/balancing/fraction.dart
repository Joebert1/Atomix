class Fraction {
  final int numerator;
  final int denominator;

  Fraction._(this.numerator, this.denominator);

  factory Fraction(int n, int d) {
    if (d == 0) throw ArgumentError('Denominator cannot be zero.');
    final sign = (n < 0) ^ (d < 0) ? -1 : 1;
    final absN = n.abs();
    final absD = d.abs();
    final g = absN.gcd(absD);
    return Fraction._(sign * (absN ~/ g), absD ~/ g);
  }

  static final zero = Fraction(0, 1);
  static final one = Fraction(1, 1);

  Fraction operator +(Fraction other) {
    return Fraction(
      numerator * other.denominator + other.numerator * denominator,
      denominator * other.denominator,
    );
  }

  Fraction operator -(Fraction other) {
    return Fraction(
      numerator * other.denominator - other.numerator * denominator,
      denominator * other.denominator,
    );
  }

  Fraction operator *(Fraction other) {
    return Fraction(
      numerator * other.numerator,
      denominator * other.denominator,
    );
  }

  Fraction operator /(Fraction other) {
    return Fraction(
      numerator * other.denominator,
      denominator * other.numerator,
    );
  }

  Fraction abs() => Fraction(numerator.abs(), denominator);

  bool get isZero => numerator == 0;
  bool get isNegative => numerator < 0;
  bool get isPositive => numerator > 0;

  @override
  String toString() =>
      denominator == 1 ? '$numerator' : '$numerator/$denominator';
}

extension IntGcd on int {
  int gcd(int other) {
    var a = abs();
    var b = other.abs();
    while (b != 0) {
      var t = b;
      b = a % b;
      a = t;
    }
    return a;
  }

  int lcm(int other) {
    if (this == 0 || other == 0) return 0;
    return (abs() ~/ gcd(other)) * other.abs();
  }
}
