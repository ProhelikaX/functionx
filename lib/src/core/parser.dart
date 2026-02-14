import 'package:math_expressions/math_expressions.dart' as math hide Parser;
import 'package:petitparser/petitparser.dart';
import 'grammar.dart';

/// Result of parsing an expression or equation.
class ParseResult {
  /// The parsed expression (for single expressions).
  final math.Expression? expression;

  /// For equations, the left-hand side expression.
  final math.Expression? left;

  /// For equations, the right-hand side expression.
  final math.Expression? right;

  /// Whether this is an equation (has `=` sign).
  final bool isEquation;

  const ParseResult._({
    this.expression,
    this.left,
    this.right,
    required this.isEquation,
  });

  /// Creates a result for a single expression.
  factory ParseResult.expression(math.Expression expr) {
    return ParseResult._(expression: expr, isEquation: false);
  }

  /// Creates a result for an equation.
  factory ParseResult.equation(math.Expression left, math.Expression right) {
    return ParseResult._(left: left, right: right, isEquation: true);
  }
}

/// A parser for mathematical expressions and equations.
///
/// This parser uses explicit operator notation (e.g., `2*x` not `2x`).
/// It builds an AST using the `math_expressions` package.
///
/// Example usage:
/// ```dart
/// // Parse and extract variables
/// final vars = ExpressionParser.extractVariables('y = m*x + b');
/// print(vars); // ['b', 'm', 'x', 'y']
///
/// // Parse into AST
/// final result = ExpressionParser.parse('x^2 + 2*x + 1');
/// ```
class ExpressionParser {
  static final _grammar = ExpressionGrammar();
  static final _parser = _grammar.build();

  /// Parses the input string into a [ParseResult].
  ///
  /// Returns a [ParseResult] containing either:
  /// - A single expression (if no `=` sign)
  /// - An equation with left and right sides
  ///
  /// Throws [FormatException] if parsing fails.
  static ParseResult parse(String input) {
    final result = _parser.parse(input.trim());
    if (result is Failure) {
      throw FormatException(
        'Parsing failed: ${result.message} at position ${result.position}',
      );
    }

    final value = result.value;
    if (value is List && value.length == 3 && value[1] == '=') {
      return ParseResult.equation(
        value[0] as math.Expression,
        value[2] as math.Expression,
      );
    }
    return ParseResult.expression(value as math.Expression);
  }

  /// Extracts all variable names from an expression or equation.
  ///
  /// Returns a sorted list of unique variable names.
  /// Mathematical constants (`PI`, `EN`, `INF`) are not included.
  ///
  /// Example:
  /// ```dart
  /// ExpressionParser.extractVariables('F = m*a'); // ['F', 'a', 'm']
  /// ExpressionParser.extractVariables('y = sin(x) + 2*PI'); // ['x', 'y']
  /// ```
  /// Maximum recursion depth for variable extraction.
  static const int maxDepth = 1000;

  static List<String> extractVariables(String input) {
    try {
      final result = _parser.parse(input.trim());
      if (result is Failure) return [];

      final variables = <String>{};

      final visited = <dynamic>{};
      void collect(dynamic node, [int depth = 0]) {
        if (node == null) return;
        if (depth > maxDepth) {
          throw StateError('Maximum recursion depth of $maxDepth exceeded.');
        }
        if (visited.contains(node)) return;
        visited.add(node);

        try {
          if (node is math.Variable) {
            // 'anon' is used for bound variables that wrap expressions; we must descend into them.
            if (node.name != 'anon') {
              variables.add(node.name);
            }
          }
        } catch (_) {}

        if (node is math.Number) return;

        // Try 'args' first as it covers Functions and often Operators
        try {
          final args = (node as dynamic).args;
          if (args is List && args.isNotEmpty) {
            for (var a in args) {
              collect(a, depth + 1);
            }
            // Don't return!
          }
        } catch (_) {}

        // Fallback: Exhaustive property search for children
        try {
          collect((node as dynamic).first, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).second, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).arg, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).exp, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).expression, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).value, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).base, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).left, depth + 1);
        } catch (_) {}
        try {
          collect((node as dynamic).right, depth + 1);
        } catch (_) {}

        // Hack for BoundVariable which hides contents in toString
        try {
          final str = node.toString();
          if (str.startsWith('{') && str.endsWith('}')) {
            final inner = str.substring(1, str.length - 1);
            if (inner.trim().isNotEmpty && inner != 'anon') {
              variables.addAll(ExpressionParser.extractVariables(inner));
            }
          }
        } catch (_) {}
      }

      final value = result.value;
      if (value is List) {
        collect(value[0], 0);
        if (value.length > 2) {
          collect(value[2], 0);
        }
      } else {
        collect(value, 0);
      }

      return variables.toList()..sort();
    } catch (e) {
      return [];
    }
  }
}
