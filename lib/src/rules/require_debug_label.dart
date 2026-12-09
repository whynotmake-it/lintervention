import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class RequireDebugLabel extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Require a non-empty debugLabel (or debugName) on GlobalKeys, '
            'focus nodes, tickers, post-frame callbacks, '
            'scheduled tasks, and background isolates.',
      );

  static const ruleName = 'require_debug_label';

  static const LintCode code = LintCode(
    ruleName,
    '{0} has no {1}, so exceptions, logs, and DevTools show a generic name '
    'that does not point back to this call site.',
    correctionMessage:
        "Pass {1}: with a short, non-empty name for what it is for (e.g. {1}: "
        "'checkoutForm'). This also applies where the call is otherwise "
        'suppressed with an ignore comment.',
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
    final visitor = _RequireDebugLabelVisitor(this);
    registry
      ..addInstanceCreationExpression(this, visitor)
      ..addMethodInvocation(this, visitor);
  }
}

class _RequireDebugLabelVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final RequireDebugLabel rule;

  static const _flutterConstructors = <String, Set<String?>>{
    'FocusNode': {null},
    'FocusScopeNode': {null},
    'GlobalKey': {null},
    'Ticker': {null},
  };

  static const _schedulerMethods = {'addPostFrameCallback', 'scheduleTask'};

  static const _hooks = {
    'useFocusNode',
    'useFocusScopeNode',
  };

  static const _isolateMethods = {'run', 'spawn', 'spawnUri'};

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.staticType;
    if (type is! InterfaceType || !isFromFlutterOrUi(type.element)) {
      return;
    }
    final typeName = type.element.name;
    final constructor = node.constructorName.name?.name;
    final constructors = _flutterConstructors[typeName];
    if (typeName == null ||
        constructors == null ||
        !constructors.contains(constructor)) {
      return;
    }
    _check(
      node.argumentList,
      reportAt: node.constructorName,
      displayName: constructor == null ? typeName : '$typeName.$constructor',
      parameter: 'debugLabel',
    );
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final element = node.methodName.element;
    final name = node.methodName.name;
    if (_isIsolateMethod(element, name)) {
      _check(
        node.argumentList,
        reportAt: node.methodName,
        displayName: 'Isolate.$name',
        parameter: 'debugName',
      );
    } else if (_isSchedulerMethod(element, name) ||
        _isFlutterCompute(element, name) ||
        _isFlutterHook(element, name)) {
      _check(
        node.argumentList,
        reportAt: node.methodName,
        displayName: name,
        parameter: 'debugLabel',
      );
    }
  }

  void _check(
    ArgumentList arguments, {
    required AstNode reportAt,
    required String displayName,
    required String parameter,
  }) {
    for (final argument in arguments.arguments) {
      if (argument is NamedArgument && argument.name.lexeme == parameter) {
        if (!_isBlank(argument.argumentExpression)) {
          return;
        }
        break;
      }
    }
    rule.reportAtNode(reportAt, arguments: [displayName, parameter]);
  }

  bool _isSchedulerMethod(Element? element, String name) =>
      _schedulerMethods.contains(name) &&
      isFromFlutterOrUi(element) &&
      element?.enclosingElement?.name == 'SchedulerBinding';

  bool _isFlutterCompute(Element? element, String name) =>
      name == 'compute' &&
      isFromFlutterOrUi(element) &&
      element?.enclosingElement is LibraryElement;

  bool _isFlutterHook(Element? element, String name) =>
      _hooks.contains(name) &&
      _isFromPackage(element, 'flutter_hooks') &&
      element?.enclosingElement is LibraryElement;

  bool _isIsolateMethod(Element? element, String name) {
    final uri = element?.library?.uri;
    return _isolateMethods.contains(name) &&
        uri != null &&
        uri.isScheme('dart') &&
        uri.path == 'isolate' &&
        element?.enclosingElement?.name == 'Isolate';
  }
}

bool _isBlank(Expression expression) {
  if (expression is NullLiteral) {
    return true;
  }
  if (expression is StringLiteral) {
    return expression.stringValue?.trim().isEmpty ?? false;
  }
  return false;
}

bool _isFromPackage(Element? element, String package) {
  final uri = element?.library?.uri;
  return uri != null &&
      uri.isScheme('package') &&
      uri.pathSegments.isNotEmpty &&
      uri.pathSegments.first == package;
}
