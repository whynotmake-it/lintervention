import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

class AvoidNonNullAssertion extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow non-null assertion (!) operators that turn '
            'compile-time null safety into runtime crashes.',
      );

  static const ruleName = 'avoid_non_null_assertion';

  static const LintCode code = LintCode(
    ruleName,
    'Non-null assertion (!) bypasses null safety and throws a runtime error '
    'if the value is null.',
    correctionMessage:
        'Handle null explicitly with a local variable and null check '
        '(if (value != null)), pattern matching (if (value case final v?)), '
        'or make the type non-nullable.',
  );

  @override
  bool get canUseParsedResult => true;

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (context.isInTestDirectory) {
      return;
    }
    registry.addPostfixExpression(this, _AvoidNonNullAssertionVisitor(this));
  }
}

class _AvoidNonNullAssertionVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidNonNullAssertion rule;

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if (node.operator.type == TokenType.BANG) {
      rule.reportAtToken(node.operator);
    }
  }
}
