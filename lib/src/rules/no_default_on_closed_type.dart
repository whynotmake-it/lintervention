import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

class NoDefaultOnClosedType extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow default or wildcard catch-all cases when switching on '
            'an enum or sealed class.',
      );

  static const ruleName = 'no_default_on_closed_type';

  static const LintCode code = LintCode(
    ruleName,
    'Catch-all default or wildcard case on a closed enum or sealed type hides '
    'newly added variants.',
    correctionMessage:
        'Handle every variant explicitly so the compiler flags this switch '
        'whenever a new enum value or sealed subtype is added.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _NoDefaultOnClosedTypeVisitor(this);
    registry
      ..addSwitchStatement(this, visitor)
      ..addSwitchExpression(this, visitor);
  }
}

class _NoDefaultOnClosedTypeVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final NoDefaultOnClosedType rule;

  @override
  void visitSwitchStatement(SwitchStatement node) {
    if (!_isClosedType(node.expression.staticType)) {
      return;
    }

    for (final member in node.members) {
      if (member is SwitchDefault) {
        rule.reportAtToken(member.keyword);
      } else if (member is SwitchPatternCase &&
          member.guardedPattern.whenClause == null) {
        final pattern = member.guardedPattern.pattern;
        if (pattern is WildcardPattern && pattern.type == null) {
          rule.reportAtNode(pattern);
        }
      }
    }
  }

  @override
  void visitSwitchExpression(SwitchExpression node) {
    if (!_isClosedType(node.expression.staticType)) {
      return;
    }

    for (final switchCase in node.cases) {
      if (switchCase.guardedPattern.whenClause == null) {
        final pattern = switchCase.guardedPattern.pattern;
        if (pattern is WildcardPattern && pattern.type == null) {
          rule.reportAtNode(pattern);
        }
      }
    }
  }
}

bool _isClosedType(DartType? type) {
  if (type == null) {
    return false;
  }
  final resolved = type is TypeParameterType ? type.bound : type;
  if (resolved is! InterfaceType) {
    return false;
  }
  final element = resolved.element;
  if (element is EnumElement) {
    return true;
  }
  if (element is ClassElement && element.isSealed) {
    return true;
  }
  return false;
}
