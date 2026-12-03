import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

class NoCastFromUntyped extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow unsafe as casts and .cast() calls on dynamic or '
            'Object? values.',
      );

  static const ruleName = 'no_cast_from_untyped';

  static const LintCode code = LintCode(
    ruleName,
    'Unsafe cast from an untyped value (dynamic or Object?) throws a runtime '
    'TypeError if the value has an unexpected shape.',
    correctionMessage:
        'Narrow the value safely with a type check or pattern match '
        '(e.g. if (value case final TargetType v) { ... }) instead of using '
        'as or .cast().',
  );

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
    final visitor = _NoCastFromUntypedVisitor(this);
    registry
      ..addAsExpression(this, visitor)
      ..addMethodInvocation(this, visitor);
  }
}

class _NoCastFromUntypedVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final NoCastFromUntyped rule;

  @override
  void visitAsExpression(AsExpression node) {
    if (_isUntyped(node.expression.staticType)) {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name != 'cast') {
      return;
    }
    final targetType = node.realTarget?.staticType;
    if (targetType is! InterfaceType) {
      return;
    }
    if (!targetType.isDartCoreIterable &&
        !targetType.isDartCoreList &&
        !targetType.isDartCoreSet &&
        !targetType.isDartCoreMap) {
      return;
    }
    if (targetType.typeArguments.any(_isUntypedScalar)) {
      rule.reportAtNode(node);
    }
  }
}

bool _isUntyped(DartType? type) {
  if (type == null) {
    return false;
  }
  if (_isUntypedScalar(type)) {
    return true;
  }
  if (type is InterfaceType &&
      (type.isDartCoreList ||
          type.isDartCoreSet ||
          type.isDartCoreMap ||
          type.isDartCoreIterable)) {
    return type.typeArguments.any(_isUntypedScalar);
  }
  return false;
}

bool _isUntypedScalar(DartType type) {
  if (type is DynamicType || type.isDartCoreObject) {
    return true;
  }
  if (type is TypeParameterType) {
    final bound = type.bound;
    return bound is DynamicType || bound.isDartCoreObject;
  }
  return false;
}
