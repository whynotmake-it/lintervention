import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class PreferMotorAnimations extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow AnimationController and Flutter implicit animation '
            'widgets that have replacements in package:motor and '
            'package:motor_widgets.',
      );

  static const ruleName = 'prefer_motor_animations';

  static const LintCode code = LintCode(
    ruleName,
    '{0} uses legacy duration/curve animations instead of physics-based Motor '
    'motion.',
    correctionMessage:
        'Replace {0} with {1} so animations preserve velocity on retargeting '
        'and respect TickerRateScope.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _PreferMotorAnimationsVisitor(this);
    registry
      ..addInstanceCreationExpression(this, visitor)
      ..addNamedType(this, visitor);
  }
}

class _PreferMotorAnimationsVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final PreferMotorAnimations rule;

  static const _replacements = <String, String>{
    'AnimationController':
        'MotionController, SingleMotionController, BoundedMotionController, '
        'or TrackController from package:motor/motor.dart',
    'AnimatedAlign':
        'MotionAlign from package:motor_widgets/motor_widgets.dart',
    'AnimatedContainer':
        'MotionContainer from package:motor_widgets/motor_widgets.dart',
    'AnimatedCrossFade':
        'MotionSizeSwitcher (or MotionSwitcher) from '
        'package:motor_widgets/motor_widgets.dart',
    'AnimatedOpacity':
        'MotionOpacity from package:motor_widgets/motor_widgets.dart',
    'AnimatedPadding':
        'MotionPadding from package:motor_widgets/motor_widgets.dart',
    'AnimatedPositioned':
        'MotionPositioned from package:motor_widgets/motor_widgets.dart',
    'AnimatedRotation':
        'MotionRotation from package:motor_widgets/motor_widgets.dart',
    'AnimatedScale':
        'MotionScale from package:motor_widgets/motor_widgets.dart',
    'AnimatedSize': 'MotionSize from package:motor_widgets/motor_widgets.dart',
    'AnimatedSlide':
        'MotionSlide from package:motor_widgets/motor_widgets.dart',
    'AnimatedSwitcher':
        'MotionSwitcher (or MotionSizeSwitcher) from '
        'package:motor_widgets/motor_widgets.dart',
    'ReorderableListView':
        'MotionReorderable from package:motor_widgets/motor_widgets.dart',
    'TweenAnimationBuilder':
        'SingleMotionBuilder or MotionBuilder from package:motor/motor.dart',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.staticType;
    if (type is! InterfaceType || !isFromFlutterOrUi(type.element)) {
      return;
    }
    final typeName = type.element.name;
    final replacement = _replacements[typeName];
    if (typeName != null && replacement != null) {
      rule.reportAtNode(
        node.constructorName,
        arguments: [typeName, replacement],
      );
    }
  }

  @override
  void visitNamedType(NamedType node) {
    if (!isFlutterType(node.type, 'AnimationController')) {
      return;
    }
    if (node.parent is ConstructorName) {
      return;
    }
    const typeName = 'AnimationController';
    final replacement = _replacements[typeName];
    if (replacement != null) {
      rule.reportAtNode(node, arguments: [typeName, replacement]);
    }
  }
}
