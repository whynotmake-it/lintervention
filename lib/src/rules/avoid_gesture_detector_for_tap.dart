import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidGestureDetectorForTap extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow GestureDetector with tap handlers unless wrapped in '
            'explicit Semantics or FocusableActionDetector.',
      );

  static const ruleName = 'avoid_gesture_detector_for_tap';

  static const LintCode code = LintCode(
    ruleName,
    'GestureDetector with tap handlers has no keyboard focus, no Enter/Space '
    'activation, and no semantic button role.',
    correctionMessage:
        'Use a real button widget (FilledButton, TextButton, IconButton, '
        'InkWell), or wrap custom controls with FocusableActionDetector and '
        'Semantics(button: true). For tap targets that are not buttons (e.g. '
        'padding that focuses a text field), use Semantics(onTap: ...) without '
        'button: true so the role is not mislabeled.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addInstanceCreationExpression(
      this,
      _AvoidGestureDetectorForTapVisitor(this),
    );
  }
}

class _AvoidGestureDetectorForTapVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidGestureDetectorForTap rule;

  static const _tapHandlers = {'onTap', 'onDoubleTap', 'onLongPress'};

  static const _accessibleWrappers = {
    'Semantics',
    'MergeSemantics',
    'ExcludeSemantics',
    'FocusableActionDetector',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!isFlutterType(node.staticType, 'GestureDetector')) {
      return;
    }

    final hasTapHandler = node.argumentList.arguments.any(
      (arg) =>
          arg is NamedArgument &&
          _tapHandlers.contains(arg.name.lexeme) &&
          arg.argumentExpression is! NullLiteral,
    );
    if (!hasTapHandler) {
      return;
    }

    if (_isWrappedInAccessibleWidget(node)) {
      return;
    }

    rule.reportAtNode(node.constructorName);
  }

  bool _isWrappedInAccessibleWidget(InstanceCreationExpression node) {
    var current = node.parent;
    while (current != null &&
        current is! FunctionBody &&
        current is! ClassMember) {
      if (current is InstanceCreationExpression &&
          isFlutterTypeIn(current.staticType, _accessibleWrappers)) {
        return true;
      }
      current = current.parent;
    }
    return false;
  }
}
