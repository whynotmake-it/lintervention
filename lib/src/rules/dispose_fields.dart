import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class DisposeFields extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Require disposable fields owned by a Flutter State class to be '
            'disposed in dispose().',
      );

  static const ruleName = 'dispose_fields';

  static const LintCode code = LintCode(
    ruleName,
    'Disposable field in State is never disposed in dispose(), which leaks '
    'memory and listeners.',
    correctionMessage:
        'Call dispose(), close(), or cancel() on this field inside '
        'State.dispose() before calling super.dispose().',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _DisposeFieldsVisitor(this));
  }
}

class _DisposeFieldsVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final DisposeFields rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (!isFlutterStateClass(node)) {
      return;
    }
    final body = node.body;
    if (body is! BlockClassBody) {
      return;
    }

    final ownedDisposableFields = <String, VariableDeclaration>{};
    for (final member in body.members) {
      if (member is! FieldDeclaration || member.isStatic) {
        continue;
      }
      for (final variable in member.fields.variables) {
        final type = variable.declaredFragment?.element.type;
        if (isDisposableType(type) && !_isFrameworkOwned(type)) {
          ownedDisposableFields[variable.name.lexeme] = variable;
        }
      }
    }

    if (ownedDisposableFields.isEmpty) {
      return;
    }

    final borrowed = _findBorrowedFields(body);
    ownedDisposableFields.removeWhere(
      (name, _) => borrowed.contains(name),
    );

    if (ownedDisposableFields.isEmpty) {
      return;
    }

    final disposeMethod = findMethod(node, 'dispose');
    final disposedNames = <String>{};
    if (disposeMethod != null) {
      _collectDisposedTargets(disposeMethod.body, body, disposedNames, {});
    }

    for (final entry in ownedDisposableFields.entries) {
      if (!disposedNames.contains(entry.key)) {
        rule.reportAtToken(entry.value.name);
      }
    }
  }
}

bool _isFrameworkOwned(DartType? type) =>
    isSubtypeOf(type, typeName: 'State') ||
    isSubtypeOf(type, typeName: 'Route') ||
    isSubtypeOf(type, typeName: 'Element');

Set<String> _findBorrowedFields(BlockClassBody body) {
  final finder = _BorrowedAssignmentFinder();
  body.accept(finder);
  return finder.borrowedFields;
}

class _BorrowedAssignmentFinder extends RecursiveAstVisitor<void> {
  final borrowedFields = <String>{};

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final initializer = node.initializer;
    if (node.parent?.parent is FieldDeclaration &&
        initializer != null &&
        _isBorrowed(initializer)) {
      borrowedFields.add(node.name.lexeme);
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final lhs = node.leftHandSide;
    final rhs = node.rightHandSide;
    if (_isBorrowed(rhs)) {
      if (lhs is SimpleIdentifier) {
        borrowedFields.add(lhs.name);
      } else if (lhs is PropertyAccess && lhs.target is ThisExpression) {
        borrowedFields.add(lhs.propertyName.name);
      }
    }
    super.visitAssignmentExpression(node);
  }

  bool _isBorrowed(Expression expr) =>
      _referencesWidget(expr) || _isContextLookup(expr);

  bool _isContextLookup(Expression expr) {
    if (expr is! MethodInvocation) {
      return false;
    }
    if (_isContext(expr.realTarget)) {
      return true;
    }
    return expr.argumentList.arguments.any(
      (argument) => _isContext(argument.argumentExpression),
    );
  }

  bool _isContext(Expression? expr) =>
      expr is SimpleIdentifier && isBuildContextType(expr.staticType);

  bool _referencesWidget(Expression expr) {
    if (expr is PrefixedIdentifier && expr.prefix.name == 'widget') {
      return true;
    }
    if (expr is PropertyAccess && expr.target is SimpleIdentifier) {
      return (expr.target! as SimpleIdentifier).name == 'widget';
    }
    return false;
  }
}

void _collectDisposedTargets(
  AstNode node,
  BlockClassBody classBody,
  Set<String> disposedNames,
  Set<String> visitedMethods,
) {
  final finder = _DisposeCallFinder(disposedNames);
  node.accept(finder);

  for (final calledMethod in finder.calledSelfMethods) {
    if (visitedMethods.add(calledMethod)) {
      for (final member in classBody.members) {
        if (member is MethodDeclaration && member.name.lexeme == calledMethod) {
          _collectDisposedTargets(
            member.body,
            classBody,
            disposedNames,
            visitedMethods,
          );
        }
      }
    }
  }
}

class _DisposeCallFinder extends RecursiveAstVisitor<void> {
  new(this.disposedNames);

  final Set<String> disposedNames;
  final Set<String> calledSelfMethods = {};

  static const _disposeMethods = {'dispose', 'close', 'cancel'};

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    final target = node.realTarget;
    if (_disposeMethods.contains(name)) {
      if (target is SimpleIdentifier) {
        disposedNames.add(target.name);
      } else if (target is PropertyAccess && target.target is ThisExpression) {
        disposedNames.add(target.propertyName.name);
      }
    } else if (target == null || target is ThisExpression) {
      calledSelfMethods.add(name);
    }
    super.visitMethodInvocation(node);
  }
}
