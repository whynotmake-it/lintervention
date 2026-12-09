import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

class AvoidUnremovableCallbacksInListeners extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow inline closure literals in addListener() and '
            'removeListener() calls.',
      );

  static const ruleName = 'avoid_unremovable_callbacks_in_listeners';

  static const LintCode code = LintCode(
    ruleName,
    'Inline closures passed to addListener or removeListener create a new '
    'function instance each time and can never be removed.',
    correctionMessage:
        'Extract the callback to a named method or stored function variable '
        'and pass the same tear-off reference to both addListener and '
        'removeListener.',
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
    registry.addMethodInvocation(
      this,
      _AvoidUnremovableCallbacksInListenersVisitor(this),
    );
  }
}

class _AvoidUnremovableCallbacksInListenersVisitor
    extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidUnremovableCallbacksInListeners rule;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (name != 'addListener' && name != 'removeListener') {
      return;
    }
    if (name == 'addListener' &&
        node.staticType != null &&
        node.staticType is! VoidType) {
      return;
    }
    final args = node.argumentList.arguments;
    if (args.isEmpty) {
      return;
    }
    if (args.first is FunctionExpression) {
      rule.reportAtNode(args.first);
    }
  }
}
