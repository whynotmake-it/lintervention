import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class PreferSuperellipseShapes extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow rounded rectangles (RoundedRectangleBorder, ClipRRect, '
            'RRect, BoxDecoration.borderRadius, etc.) in favor of '
            'superellipses.',
      );

  static const ruleName = 'prefer_superellipse_shapes';

  static const LintCode code = LintCode(
    ruleName,
    'Rounded rectangle ({0}) is disallowed because superellipses are used for '
    'consistent continuous corners.',
    correctionMessage: 'Use {1} instead of {0}.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _PreferSuperellipseShapesVisitor(this);
    registry
      ..addInstanceCreationExpression(this, visitor)
      ..addMethodInvocation(this, visitor)
      ..addNamedType(this, visitor);
  }
}

class _PreferSuperellipseShapesVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final PreferSuperellipseShapes rule;

  static const _directTypeReplacements = <String, String>{
    'RoundedRectangleBorder': 'RoundedSuperellipseBorder',
    'ClipRRect': 'ClipRSuperellipse',
    'RRect': 'RSuperellipse',
  };

  static const _borderRadiusWidgetReplacements = <String, String>{
    'BoxDecoration':
        'ShapeDecoration(shape: RoundedSuperellipseBorder(borderRadius: ...))',
    'Material': 'Material(shape: RoundedSuperellipseBorder(borderRadius: ...))',
    'InkWell':
        'InkWell(customBorder: RoundedSuperellipseBorder(borderRadius: ...))',
    'InkResponse':
        'InkResponse(customBorder: RoundedSuperellipseBorder(borderRadius: '
        '...))',
    'PhysicalModel':
        'PhysicalShape(clipper: ShapeBorderClipper(shape: '
        'RoundedSuperellipseBorder(borderRadius: ...)))',
  };

  static const _methodReplacements = <String, String>{
    'drawRRect': 'drawRSuperellipse',
    'clipRRect': 'clipRSuperellipse',
    'addRRect': 'addRSuperellipse',
    'drawDRRect': 'drawRSuperellipse (or nested RSuperellipse paths)',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.staticType;
    if (type is! InterfaceType || !isFromFlutterOrUi(type.element)) {
      return;
    }
    final typeName = type.element.name;
    if (typeName == null) {
      return;
    }

    final directReplacement = _directTypeReplacements[typeName];
    if (directReplacement != null) {
      rule.reportAtNode(
        node.constructorName,
        arguments: [typeName, directReplacement],
      );
      return;
    }

    final borderRadiusReplacement = _borderRadiusWidgetReplacements[typeName];
    if (borderRadiusReplacement != null) {
      for (final arg in node.argumentList.arguments) {
        if (arg is NamedArgument &&
            arg.name.lexeme == 'borderRadius' &&
            arg.argumentExpression is! NullLiteral) {
          rule.reportAtNode(
            arg,
            arguments: [
              '$typeName(borderRadius: ...)',
              borderRadiusReplacement,
            ],
          );
        }
      }
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final methodName = node.methodName.name;
    final replacement = _methodReplacements[methodName];
    if (replacement == null) {
      return;
    }
    final targetType = node.realTarget?.staticType;
    if (isSubtypeOf(targetType, typeName: 'Canvas') ||
        isSubtypeOf(targetType, typeName: 'Path')) {
      rule.reportAtNode(
        node.methodName,
        arguments: ['$methodName()', replacement],
      );
    }
  }

  @override
  void visitNamedType(NamedType node) {
    if (!isFlutterType(node.type, 'RRect')) {
      return;
    }
    if (node.parent is ConstructorName) {
      return;
    }
    rule.reportAtNode(node, arguments: ['RRect', 'RSuperellipse']);
  }
}
