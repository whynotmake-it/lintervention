import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidDisposingLateFields extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow disposing late fields inside Flutter State.dispose().',
      );

  static const ruleName = 'avoid_disposing_late_fields';

  static const LintCode code = LintCode(
    ruleName,
    'Disposing a late field in dispose() throws LateInitializationError if '
    'the field was never initialized.',
    correctionMessage:
        'Declare the field as nullable (e.g. Controller? _controller;) and '
        'dispose it safely with _controller?.dispose() instead of using late.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _AvoidDisposingLateFieldsVisitor(this));
  }
}

class _AvoidDisposingLateFieldsVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidDisposingLateFields rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (!isFlutterStateClass(node)) {
      return;
    }
    final body = node.body;
    if (body is! BlockClassBody) {
      return;
    }

    final lateFields = <String>{};
    for (final member in body.members) {
      if (member is FieldDeclaration &&
          !member.isStatic &&
          member.fields.lateKeyword != null) {
        for (final variable in member.fields.variables) {
          if (variable.initializer == null) {
            lateFields.add(variable.name.lexeme);
          }
        }
      }
    }

    lateFields.removeAll(_fieldsAlwaysAssignedInInitState(node));
    if (lateFields.isEmpty) {
      return;
    }

    final disposeMethod = findMethod(node, 'dispose');
    if (disposeMethod == null) {
      return;
    }

    disposeMethod.body.accept(_LateDisposeFinder(rule, lateFields));
  }
}

Set<String> _fieldsAlwaysAssignedInInitState(ClassDeclaration node) {
  final body = findMethod(node, 'initState')?.body;
  if (body is! BlockFunctionBody) {
    return const {};
  }
  final assigned = <String>{};
  for (final statement in body.block.statements) {
    if (_canReturn(statement)) {
      break;
    }
    if (statement is! ExpressionStatement) {
      continue;
    }
    final expression = statement.expression;
    if (expression is! AssignmentExpression ||
        expression.operator.type != TokenType.EQ) {
      continue;
    }
    switch (expression.leftHandSide) {
      case SimpleIdentifier(:final name):
        assigned.add(name);
      case PropertyAccess(target: ThisExpression(), :final propertyName):
        assigned.add(propertyName.name);
      case _:
        break;
    }
  }
  return assigned;
}

bool _canReturn(Statement statement) {
  final finder = _ReturnFinder();
  statement.accept(finder);
  return finder.found;
}

class _ReturnFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitReturnStatement(ReturnStatement node) {
    found = true;
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}
}

class _LateDisposeFinder extends RecursiveAstVisitor<void> {
  new(this.rule, this.lateFields);

  final AvoidDisposingLateFields rule;
  final Set<String> lateFields;

  static const _disposeMethods = {'dispose', 'close', 'cancel'};

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_disposeMethods.contains(node.methodName.name)) {
      final target = node.realTarget;
      String? targetName;
      if (target is SimpleIdentifier) {
        targetName = target.name;
      } else if (target is PropertyAccess && target.target is ThisExpression) {
        targetName = target.propertyName.name;
      }
      if (targetName != null && lateFields.contains(targetName)) {
        rule.reportAtNode(node);
      }
    }
    super.visitMethodInvocation(node);
  }
}
