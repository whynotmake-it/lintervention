import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

class AvoidConditionalHooks extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow calling Flutter hooks conditionally, inside loops, or '
            'after an early return.',
      );

  static const ruleName = 'avoid_conditional_hooks';

  static const LintCode code = LintCode(
    ruleName,
    'Calling a hook conditionally, in a loop, or after an early return '
    'violates the Rules of Hooks and corrupts hook state across rebuilds.',
    correctionMessage:
        'Call all hooks unconditionally at the top level of build() (or your '
        'custom use* hook) in the same order on every rebuild, and place '
        'conditionals inside the hook callback or after all hook calls.',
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
    registry.addMethodInvocation(this, _AvoidConditionalHooksVisitor(this));
  }
}

class _AvoidConditionalHooksVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidConditionalHooks rule;

  static final _hookNamePattern = RegExp('^use[A-Z]');

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target != null) {
      return;
    }
    if (!_hookNamePattern.hasMatch(node.methodName.name)) {
      return;
    }

    final enclosingBody = _findEnclosingHookContext(node);
    if (enclosingBody == null) {
      return;
    }

    if (_isInsideConditionalOrLoop(node, enclosingBody) ||
        _isAfterEarlyReturn(node, enclosingBody)) {
      rule.reportAtNode(node);
    }
  }
}

FunctionBody? _findEnclosingHookContext(AstNode node) {
  var current = node.parent;
  while (current != null) {
    if (current is MethodDeclaration) {
      final name = current.name.lexeme;
      if (name == 'build' || RegExp('^_?use[A-Z]').hasMatch(name)) {
        return current.body;
      }
      return null;
    }
    if (current is FunctionDeclaration) {
      if (RegExp('^_?use[A-Z]').hasMatch(current.name.lexeme)) {
        return current.functionExpression.body;
      }
      return null;
    }
    if (current is FunctionExpression) {
      final parent = current.parent;
      if (parent is NamedArgument && parent.name.lexeme == 'builder') {
        return current.body;
      }
      if (parent is! FunctionDeclaration) {
        return null;
      }
    }
    current = current.parent;
  }
  return null;
}

bool _isInsideConditionalOrLoop(AstNode node, FunctionBody boundary) {
  var child = node;
  var current = node.parent;
  while (current != null && current != boundary) {
    switch (current) {
      case IfStatement():
        if (child != current.expression) {
          return true;
        }
      case IfElement():
        if (child != current.expression) {
          return true;
        }
      case ConditionalExpression():
        if (child != current.condition) {
          return true;
        }
      case SwitchStatement():
        if (child != current.expression) {
          return true;
        }
      case SwitchExpression():
        if (child != current.expression) {
          return true;
        }
      case ForStatement():
      case WhileStatement():
      case DoStatement():
      case ForElement():
        return true;
      case BinaryExpression():
        final op = current.operator.type;
        if ((op == TokenType.AMPERSAND_AMPERSAND ||
                op == TokenType.BAR_BAR ||
                op == TokenType.QUESTION_QUESTION) &&
            child == current.rightOperand) {
          return true;
        }
      case AssignmentExpression():
        if (current.operator.type == TokenType.QUESTION_QUESTION_EQ &&
            child == current.rightHandSide) {
          return true;
        }
    }
    child = current;
    current = current.parent;
  }
  return false;
}

bool _isAfterEarlyReturn(AstNode node, FunctionBody boundary) {
  if (boundary is! BlockFunctionBody) {
    return false;
  }
  final statements = boundary.block.statements;
  Statement? containingStatement;
  AstNode? current = node;
  while (current != null && current != boundary.block) {
    if (current is Statement && current.parent == boundary.block) {
      containingStatement = current;
      break;
    }
    current = current.parent;
  }
  if (containingStatement == null) {
    return false;
  }

  for (final statement in statements) {
    if (statement == containingStatement) {
      return false;
    }
    if (_containsReturn(statement)) {
      return true;
    }
  }
  return false;
}

bool _containsReturn(Statement statement) {
  final finder = _ReturnFinder();
  statement.accept(finder);
  return finder.found;
}

class _ReturnFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitReturnStatement(ReturnStatement node) {
    found = true;
  }
}
