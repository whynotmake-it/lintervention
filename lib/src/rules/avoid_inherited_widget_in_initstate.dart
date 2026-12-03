import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidInheritedWidgetInInitState extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow looking up InheritedWidgets inside State.initState().',
      );

  static const ruleName = 'avoid_inherited_widget_in_initstate';

  static const LintCode code = LintCode(
    ruleName,
    'Reading an InheritedWidget inside initState() throws a runtime error '
    'because the widget is not yet attached to its inherited dependencies.',
    correctionMessage:
        'Move this lookup to didChangeDependencies() or build(), or use '
        'context.getInheritedWidgetOfExactType() for a one-time '
        'non-subscribing read.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(
      this,
      _AvoidInheritedWidgetInInitStateVisitor(this),
    );
  }
}

class _AvoidInheritedWidgetInInitStateVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidInheritedWidgetInInitState rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (!isFlutterStateClass(node)) {
      return;
    }
    final initState = findMethod(node, 'initState');
    if (initState == null) {
      return;
    }
    initState.body.accept(_InheritedLookupFinder(rule));
  }
}

class _InheritedLookupFinder extends RecursiveAstVisitor<void> {
  new(this.rule);

  final AvoidInheritedWidgetInInitState rule;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (name == 'dependOnInheritedWidgetOfExactType' ||
        name == 'dependOnInheritedElement') {
      if (isBuildContextType(node.realTarget?.staticType)) {
        rule.reportAtNode(node);
        return;
      }
    }

    if (name == 'of' || name == 'maybeOf' || name.endsWith('Of')) {
      final element = node.methodName.element;
      if (element is MethodElement && element.isStatic) {
        final hasListenFalse = node.argumentList.arguments.any(
          (arg) =>
              arg is NamedArgument &&
              arg.name.lexeme == 'listen' &&
              arg.argumentExpression is BooleanLiteral &&
              !(arg.argumentExpression as BooleanLiteral).value,
        );
        if (!hasListenFalse) {
          final hasContextArg = node.argumentList.arguments.any(
            (arg) => isBuildContextType(arg.argumentExpression.staticType),
          );
          if (hasContextArg) {
            rule.reportAtNode(node);
            return;
          }
        }
      }
    }

    super.visitMethodInvocation(node);
  }
}
