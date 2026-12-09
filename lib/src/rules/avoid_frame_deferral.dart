import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidFrameDeferral extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow deferring work to the next frame via '
            'addPostFrameCallback, scheduleFrameCallback, scheduleFrame, or '
            'endOfFrame, and to a microtask or zero-delay timer inside State '
            'and RenderObject classes.',
      );

  static const ruleName = 'avoid_frame_deferral';

  static const LintCode code = LintCode(
    ruleName,
    'Deferring work to a later frame, microtask, or zero-delay timer masks '
    'state or layout ordering bugs and causes single-frame visual glitches.',
    correctionMessage:
        'Fix the ordering at its cause. Perform side effects of a state change '
        'where that state changes (the state layer or the event handler), not '
        'in widget lifecycle methods. React to state changes by subscribing '
        'to them (a listener) instead of comparing values in build and '
        'deferring. When a child would report to its parent during init or '
        'build, let the parent derive the value or snapshot it when the event '
        'happens. Get layout results into widgets with LayoutBuilder or '
        'invokeLayoutCallback, or apply them at paint time. Only where Flutter '
        'forbids synchronous mutation (e.g. a locked Navigator), add '
        '// ignore: lintervention/avoid_frame_deferral and give '
        'addPostFrameCallback a debugLabel naming why it has to wait.',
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
    final visitor = _AvoidFrameDeferralVisitor(this);
    registry
      ..addMethodInvocation(this, visitor)
      ..addInstanceCreationExpression(this, visitor)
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
    if (_isMicrotaskCall(node) && _inStateOrRenderObject(node)) {
      rule.reportAtNode(node);
      return;
    }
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
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (_isDeferringConstructor(node) && _inStateOrRenderObject(node)) {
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

bool _isMicrotaskCall(MethodInvocation node) {
  final element = node.methodName.element;
  if (!_isFromDartAsync(element)) {
    return false;
  }
  return switch (node.methodName.name) {
    'scheduleMicrotask' => element?.enclosingElement is LibraryElement,
    'run' => element?.enclosingElement?.name == 'Timer',
    _ => false,
  };
}

bool _isDeferringConstructor(InstanceCreationExpression node) {
  final type = node.staticType;
  if (type is! InterfaceType || !_isFromDartAsync(type.element)) {
    return false;
  }
  final constructor = node.constructorName.name?.name;
  final arguments = node.argumentList.arguments;
  return switch ((type.element.name, constructor)) {
    ('Future', null) || ('Future', 'microtask') => true,
    ('Future', 'delayed') || ('Timer', null) =>
      arguments.isNotEmpty &&
          _isZeroDuration(arguments.first.argumentExpression),
    _ => false,
  };
}

bool _isZeroDuration(Expression expression) {
  if (expression is PrefixedIdentifier) {
    return expression.identifier.name == 'zero' &&
        expression.prefix.name == 'Duration';
  }
  if (expression is InstanceCreationExpression &&
      expression.constructorName.type.name.lexeme == 'Duration') {
    return expression.argumentList.arguments.every((argument) {
      final value = argument.argumentExpression;
      return value is IntegerLiteral && value.value == 0;
    });
  }
  return false;
}

bool _isFromDartAsync(Element? element) {
  final uri = element?.library?.uri;
  return uri != null && uri.isScheme('dart') && uri.path == 'async';
}

bool _inStateOrRenderObject(AstNode node) {
  final declaration = node.thisOrAncestorOfType<ClassDeclaration>();
  if (declaration == null) {
    return false;
  }
  return isFlutterStateClass(declaration) ||
      isSubtypeOf(
        declaration.declaredFragment?.element.thisType,
        typeName: 'RenderObject',
      );
}
