import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

class AvoidDirectCollectionEquality extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow comparing List, Set, or Map directly with == or !=.',
      );

  static const ruleName = 'avoid_direct_collection_equality';

  static const LintCode code = LintCode(
    ruleName,
    'Comparing List, Set, or Map with == or != checks reference identity, '
    'not element equality.',
    correctionMessage:
        'Use listEquals/setEquals/mapEquals (package:flutter/foundation.dart), '
        'ListEquality/SetEquality/MapEquality (package:collection), or '
        'identical() if reference equality is intended.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addBinaryExpression(
      this,
      _AvoidDirectCollectionEqualityVisitor(this),
    );
  }
}

class _AvoidDirectCollectionEqualityVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidDirectCollectionEquality rule;

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final op = node.operator.type;
    if (op != TokenType.EQ_EQ && op != TokenType.BANG_EQ) {
      return;
    }
    if (node.leftOperand is NullLiteral || node.rightOperand is NullLiteral) {
      return;
    }
    final leftType = node.leftOperand.staticType;
    final rightType = node.rightOperand.staticType;
    if (_overridesEquality(leftType)) {
      return;
    }
    if (_isCoreCollection(leftType) || _isCoreCollection(rightType)) {
      rule.reportAtNode(node);
    }
  }
}

bool _isCoreCollection(DartType? type) {
  if (type is! InterfaceType) {
    return false;
  }
  return type.isDartCoreList || type.isDartCoreSet || type.isDartCoreMap;
}

bool _overridesEquality(DartType? type) {
  if (type is! InterfaceType || _isCoreCollection(type)) {
    return false;
  }
  final element = type.element;
  final eq = element.lookUpMethod(name: '==', library: element.library);
  final enclosing = eq?.enclosingElement;
  return enclosing != null && enclosing.name != 'Object';
}
