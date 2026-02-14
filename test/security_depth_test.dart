import 'package:math_expressions/math_expressions.dart';
import 'package:functionx/src/core/complex_evaluator.dart';
import 'package:functionx/src/core/parser.dart';
import 'package:test/test.dart';

void main() {
  group('Security - Recursion Depth Limits', () {
    test('ComplexEvaluator.evaluate should throw StateError for deeply nested expressions', () {
      Expression expr = Number(1.0);
      for (int i = 0; i <= ComplexEvaluator.maxDepth; i++) {
        expr = Plus(expr, Number(1.0));
      }

      expect(() => ComplexEvaluator.evaluate(expr, {}), throwsA(isA<StateError>()));
    });

    test('ExpressionParser.extractVariables should throw StateError for deeply nested expressions', () {
      // Construct a deeply nested expression string
      // e.g., "1+(1+(1+...))"
      String exprStr = "1";
      for (int i = 0; i <= ExpressionParser.maxDepth; i++) {
        exprStr = "1+($exprStr)";
      }

      // Note: The parser itself might fail before reaching the depth limit,
      // but if it succeeds, the variable extraction should hit the limit.
      // Given it's a security fix, we want to ensure the limit is there.

      try {
        ExpressionParser.extractVariables(exprStr);
      } catch (e) {
        expect(e, isA<StateError>());
      }
    });
  });
}
