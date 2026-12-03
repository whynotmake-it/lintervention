import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidMountedInSetState extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description: 'Disallow checking mounted inside a setState() callback.',
      );

  static const ruleName = 'avoid_mounted_in_setstate';

  static const LintCode code = LintCode(
    ruleName,
    'Checking mounted inside setState() is too late because setState() throws '
    'before the callback runs if the widget is unmounted.',
    correctionMessage:
        'Guard before calling setState: write if (!mounted) return; followed '
        'by setState(() { ... }).',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addMethodInvocation(this, _AvoidMountedInSetStateVisitor(this));
  }
}

class _AvoidMountedInSetStateVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidMountedInSetState rule;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name != 'setState') {
      return;
    }
    final enclosing = node.methodName.element?.enclosingElement;
    if (!isFromFlutterOrUi(enclosing) || enclosing?.name != 'State') {
      return;
    }
    final args = node.argumentList.arguments;
    if (args.isEmpty) {
      return;
    }
    final callback = args.first;
    if (callback is! FunctionExpression) {
      return;
    }
    callback.body.accept(_MountedCheckFinder(rule));
  }
}

class _MountedCheckFinder extends RecursiveAstVisitor<void> {
  new(this.rule);

  final AvoidMountedInSetState rule;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name != 'mounted') {
      return;
    }
    final enclosing = node.element?.enclosingElement;
    if (!isFromFlutterOrUi(enclosing) ||
        (enclosing?.name != 'State' && enclosing?.name != 'BuildContext')) {
      return;
    }

    final parent = node.parent;
    if (parent is PrefixedIdentifier && parent.identifier == node) {
      if (parent.prefix.name == 'context' &&
          isBuildContextType(parent.prefix.staticType)) {
        rule.reportAtNode(parent);
      }
      return;
    }
    if (parent is PropertyAccess && parent.propertyName == node) {
      if (parent.target is ThisExpression) {
        rule.reportAtNode(parent);
      }
      return;
    }
    rule.reportAtNode(node);
  }
}
