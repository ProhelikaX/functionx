import 'dart:math' as math;

/// Represents a complex number z = real + imaginary * i
class Complex {
  /// Real component of the complex number.
  final double real;

  /// Imaginary component of the complex number.
  final double imaginary;

  /// Creates a complex number `real + imaginary * i`.
  ///
  /// The [imaginary] part defaults to `0` for real numbers.
  ///
  /// Example:
  /// ```dart
  /// final z = Complex(1.0, 2.0); // 1 + 2i
  /// ```
  const Complex(this.real, [this.imaginary = 0]);

  /// The imaginary unit `i` (0 + 1i).
  static const i = Complex(0, 1);

  /// Complex number `1 + 0i`.
  static const one = Complex(1, 0);

  /// Complex number `0 + 0i`.
  static const zero = Complex(0, 0);

  /// Returns true if the imaginary part is zero (the number is strictly real).
  bool get isReal => imaginary == 0;

  /// Returns true if either the real or imaginary component is `NaN`.
  bool get isNaN => real.isNaN || imaginary.isNaN;

  /// Returns true if either the real or imaginary component is infinite.
  bool get isInfinite => real.isInfinite || imaginary.isInfinite;

  /// Returns true if both real and imaginary parts are finite (not NaN or infinite).
  bool get isFinite => real.isFinite && imaginary.isFinite;

  // Basic arithmetic
  /// Adds [other] to this complex number. Supports `Complex` and `num`.
  ///
  /// Throws [ArgumentError] if [other] is not a supported type.
  Complex operator +(Object other) {
    if (other is Complex) {
      return Complex(real + other.real, imaginary + other.imaginary);
    } else if (other is num) {
      return Complex(real + other, imaginary);
    }
    throw ArgumentError('Cannot add Complex to ${other.runtimeType}');
  }

  /// Subtracts [other] from this complex number. Supports `Complex` and `num`.
  ///
  /// Throws [ArgumentError] if [other] is not a supported type.
  Complex operator -(Object other) {
    if (other is Complex) {
      return Complex(real - other.real, imaginary - other.imaginary);
    } else if (other is num) {
      return Complex(real - other, imaginary);
    }
    throw ArgumentError('Cannot subtract ${other.runtimeType} from Complex');
  }

  /// Multiplies this complex number by [other]. Supports `Complex` and `num`.
  ///
  /// Throws [ArgumentError] if [other] is not a supported type.
  Complex operator *(Object other) {
    if (other is Complex) {
      return Complex(
        real * other.real - imaginary * other.imaginary,
        real * other.imaginary + imaginary * other.real,
      );
    } else if (other is num) {
      return Complex(real * other, imaginary * other);
    }
    throw ArgumentError('Cannot multiply Complex by ${other.runtimeType}');
  }

  /// Divides this complex number by [other]. Supports `Complex` and `num`.
  ///
  /// Throws [ArgumentError] if [other] is not a supported type.
  Complex operator /(Object other) {
    if (other is Complex) {
      final denom = other.real * other.real + other.imaginary * other.imaginary;
      return Complex(
        (real * other.real + imaginary * other.imaginary) / denom,
        (imaginary * other.real - real * other.imaginary) / denom,
      );
    } else if (other is num) {
      return Complex(real / other, imaginary / other);
    }
    throw ArgumentError('Cannot divide Complex by ${other.runtimeType}');
  }

  /// Returns the additive inverse (-z) of this complex number.
  Complex operator -() => Complex(-real, -imaginary);

  // Functions

  /// Returns the magnitude (absolute value) of the complex number.
  ///
  /// Computed as sqrt(real^2 + imaginary^2).
  double abs() => math.sqrt(real * real + imaginary * imaginary);

  /// Returns the principal square root of this complex number.
  ///
  /// The principal root is chosen such that the real part is non-negative when possible.
  Complex sqrt() {
    final r = abs();
    return Complex(
      math.sqrt((r + real) / 2),
      (imaginary >= 0 ? 1 : -1) * math.sqrt((r - real) / 2),
    );
  }

  /// Returns the complex exponential `e^(a+bi) = e^a (cos b + i sin b)`.
  Complex exp() {
    final ea = math.exp(real);
    return Complex(ea * math.cos(imaginary), ea * math.sin(imaginary));
  }

  /// Returns the principal complex natural logarithm `log(z) = ln|z| + i*arg(z)`.
  Complex log() {
    return Complex(math.log(abs()), math.atan2(imaginary, real));
  }

  /// Returns the complex sine of this number.
  ///
  /// For `z = a + bi`, `sin(z) = sin(a) cosh(b) + i cos(a) sinh(b)`.
  Complex sin() {
    return Complex(
      math.sin(real) * _cosh(imaginary),
      math.cos(real) * _sinh(imaginary),
    );
  }

  /// Returns the complex cosine of this number.
  ///
  /// For `z = a + bi`, `cos(z) = cos(a) cosh(b) - i sin(a) sinh(b)`.
  Complex cos() {
    return Complex(
      math.cos(real) * _cosh(imaginary),
      -math.sin(real) * _sinh(imaginary),
    );
  }

  /// Returns the complex tangent of this number.
  Complex tan() {
    final d = math.cos(2 * real) + _cosh(2 * imaginary);
    return Complex(math.sin(2 * real) / d, _sinh(2 * imaginary) / d);
  }

  /// Raises this complex number to [exponent]. Accepts `num` or `Complex`.
  ///
  /// For complex exponentiation, uses `a^b = exp(b * log(a))`. Returns `0` when
  /// the base is zero. Throws [ArgumentError] for unsupported exponent types.
  Complex pow(Object exponent) {
    if (exponent is num) return pow(Complex(exponent.toDouble()));
    if (exponent is Complex) {
      if (real == 0 && imaginary == 0) return Complex.zero;
      // a^b = exp(b * log(a))
      return (exponent * log()).exp();
    }
    throw ArgumentError('Invalid exponent type');
  }

  static double _sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
  static double _cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;

  @override
  String toString() {
    if (isNaN) return 'NaN';

    // Formatting helper
    String fmt(double v) {
      if (v == v.roundToDouble()) return v.toInt().toString();
      return v.toStringAsFixed(4).replaceAll(RegExp(r'\.?0+$'), '');
    }

    if (imaginary == 0) return fmt(real);

    final sign = imaginary >= 0 ? '+' : '-';
    final im = imaginary.abs();

    // Special case for just "i" or "-i"
    final imStr = im == 1 ? 'i' : '${fmt(im)}i';

    if (real == 0) return imaginary >= 0 ? imStr : '-$imStr';

    return '${fmt(real)} $sign $imStr';
  }
}
