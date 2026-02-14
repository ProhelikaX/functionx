import 'package:math_expressions/math_expressions.dart' as math hide Parser;
import 'package:petitparser/petitparser.dart';
import 'equation_grammar.dart';

class ExplicitEquationParser {
  static final _definition = EquationGrammarDefinition();
  static final _parser = _definition.build();

  /// Parses the input string into a MathExpression or a List for equation.
  static dynamic parse(String input) {
    final result = _parser.parse(input.trim());
    if (result is Failure) {
      throw FormatException(
        'Parsing failed: ${result.message} at ${result.position}',
      );
    }
    return result.value;
  }

  /// Maximum recursion depth for variable extraction.
  static const int maxDepth = 1000;

  /// Extracts variable names from the equation.
  static List<String> extractVariables(String input) {
    // try {
    final parsed = parse(input);
    final variables = <String>{};

    final visited = <dynamic>{};
    void collect(dynamic node, [int depth = 0]) {
      if (node == null) return;
      if (depth > maxDepth) {
        throw StateError('Maximum recursion depth of $maxDepth exceeded.');
      }
      if (visited.contains(node)) return;
      visited.add(node);

      if (node is List) {
        for (final item in node) {
          collect(item, depth + 1);
        }
        return;
      }

      try {
        if (node is math.Variable) {
          // 'anon' is used for bound variables that wrap expressions; we must descend into them.
          if (node.name != 'anon') {
            variables.add(node.name);
          }
        }
      } catch (_) {}

      if (node is math.Number) return;

      // Try 'args' first
      try {
        final args = (node as dynamic).args;
        if (args is List && args.isNotEmpty) {
          for (var a in args) {
            collect(a, depth + 1);
          }
          // Don't return, allow fallbacks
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
      try {
        collect((node as dynamic).exponent, depth + 1);
      } catch (_) {}

      // Hack for BoundVariable which hides contents in toString
      // Some versions of math_expressions wrap content in BoundVariable with name 'anon'.
      try {
        final str = node.toString();
        if (str.startsWith('{') && str.endsWith('}')) {
          final inner = str.substring(1, str.length - 1);
          if (inner.trim().isNotEmpty && inner != 'anon') {
            variables.addAll(ExplicitEquationParser.extractVariables(inner));
          }
        }
      } catch (_) {}
    }

    collect(parsed);

    return variables.toList()..sort();
    // } catch (e) {
    //   return [];
    // }
  }
}
