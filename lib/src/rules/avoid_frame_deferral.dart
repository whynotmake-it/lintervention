import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidFrameDeferral extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow deferring work to the next frame via '
            'addPostFrameCallback, scheduleFrameCallback, scheduleFrame, or '
            'endOfFrame.',
      );

  static const ruleName = 'avoid_frame_deferral';

  static const LintCode code = LintCode(
    ruleName,
    'Deferring work to the next frame masks state or layout ordering bugs and '
    'causes single-frame visual glitches.',
    correctionMessage:
        'Fix the ordering at its cause: drive updates from state, a listener, '
        'didUpdateWidget, a LayoutBuilder/controller, or the triggering event '
        'handler instead of deferring to the next frame.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _AvoidFrameDeferralVisitor(this);
    registry
      ..addMethodInvocation(this, visitor)
      ..addPropertyAccess(this, visitor)
      ..addPrefixedIdentifier(this, visitor);
  }
}

class _AvoidFrameDeferralVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidFrameDeferral rule;

  static const _deferredMethods = {
    'addPostFrameCallback',
    'scheduleFrameCallback',
    'scheduleFrame',
  };

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (!_deferredMethods.contains(node.methodName.name)) {
      return;
    }
    final targetType = node.realTarget?.staticType;
    if (isSubtypeOf(targetType, typeName: 'SchedulerBinding') ||
        isSubtypeOf(targetType, typeName: 'WidgetsBinding')) {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    if (node.propertyName.name != 'endOfFrame') {
      return;
    }
    final targetType = node.realTarget.staticType;
    if (isSubtypeOf(targetType, typeName: 'SchedulerBinding') ||
        isSubtypeOf(targetType, typeName: 'WidgetsBinding')) {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.identifier.name != 'endOfFrame') {
      return;
    }
    final targetType = node.prefix.staticType;
    if (isSubtypeOf(targetType, typeName: 'SchedulerBinding') ||
        isSubtypeOf(targetType, typeName: 'WidgetsBinding')) {
      rule.reportAtNode(node);
    }
  }
}
