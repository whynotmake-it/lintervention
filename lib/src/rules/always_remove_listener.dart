import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AlwaysRemoveListener extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Require listeners added via addListener() in Flutter State to '
            'be removed in dispose().',
      );

  static const ruleName = 'always_remove_listener';

  static const LintCode code = LintCode(
    ruleName,
    'Listener added in State is never removed in dispose(), leaking the State '
    'and firing callbacks after unmount.',
    correctionMessage:
        'Call removeListener(...) with the same callback in dispose() (or '
        'dispose the owned controller in dispose()).',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _AlwaysRemoveListenerVisitor(this));
  }
}

class _AlwaysRemoveListenerVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AlwaysRemoveListener rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (!isFlutterStateClass(node)) {
      return;
    }
    final body = node.body;
    if (body is! BlockClassBody) {
      return;
    }

    final added = <MethodInvocation>[];
    body.accept(_AddListenerFinder(added));
    if (added.isEmpty) {
      return;
    }

    final disposeMethod = findMethod(node, 'dispose');
    final removedTargets = <String>{};
    final disposedTargets = <String>{};
    if (disposeMethod != null) {
      _collectRemovedOrDisposed(
        disposeMethod.body,
        body,
        removedTargets,
        disposedTargets,
        {},
      );
    }

    for (final invocation in added) {
      final targetKey = _targetKey(invocation.realTarget);
      if (targetKey == null) {
        continue;
      }
      if (!removedTargets.contains(targetKey) &&
          !disposedTargets.contains(targetKey)) {
        rule.reportAtNode(invocation);
      }
    }
  }
}

String? _targetKey(Expression? target) {
  if (target == null) {
    return null;
  }
  return target.toSource().replaceFirst('this.', '');
}

void _collectRemovedOrDisposed(
  AstNode node,
  BlockClassBody classBody,
  Set<String> removedTargets,
  Set<String> disposedTargets,
  Set<String> visitedMethods,
) {
  final finder = _RemoveOrDisposeFinder(removedTargets, disposedTargets);
  node.accept(finder);

  for (final calledMethod in finder.calledSelfMethods) {
    if (visitedMethods.add(calledMethod)) {
      for (final member in classBody.members) {
        if (member is MethodDeclaration && member.name.lexeme == calledMethod) {
          _collectRemovedOrDisposed(
            member.body,
            classBody,
            removedTargets,
            disposedTargets,
            visitedMethods,
          );
        }
      }
    }
  }
}

class _AddListenerFinder extends RecursiveAstVisitor<void> {
  new(this.invocations);

  final List<MethodInvocation> invocations;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'addListener') {
      invocations.add(node);
    }
    super.visitMethodInvocation(node);
  }
}

class _RemoveOrDisposeFinder extends RecursiveAstVisitor<void> {
  new(this.removedTargets, this.disposedTargets);

  final Set<String> removedTargets;
  final Set<String> disposedTargets;
  final Set<String> calledSelfMethods = {};

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    final target = node.realTarget;
    if (name == 'removeListener') {
      final key = _targetKey(target);
      if (key != null) {
        removedTargets.add(key);
      }
    } else if (name == 'dispose') {
      final key = _targetKey(target);
      if (key != null) {
        disposedTargets.add(key);
      }
    } else if (target == null || target is ThisExpression) {
      calledSelfMethods.add(name);
    }
    super.visitMethodInvocation(node);
  }
}
