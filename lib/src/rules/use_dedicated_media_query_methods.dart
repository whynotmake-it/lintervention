import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class UseDedicatedMediaQueryMethods extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Prefer dedicated MediaQuery.<property>Of(context) methods over '
            'MediaQuery.of(context).<property>.',
      );

  static const ruleName = 'use_dedicated_media_query_methods';

  static const LintCode code = LintCode(
    ruleName,
    'MediaQuery.of(context).{0} subscribes to all MediaQuery changes and '
    'causes unnecessary rebuilds (e.g. during keyboard animations).',
    correctionMessage:
        'Use MediaQuery.{1}(context) instead to subscribe only to this '
        'specific property.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addPropertyAccess(
      this,
      _UseDedicatedMediaQueryMethodsVisitor(this),
    );
  }
}

class _UseDedicatedMediaQueryMethodsVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final UseDedicatedMediaQueryMethods rule;

  static const _dedicatedMethods = <String, String>{
    'size': 'sizeOf',
    'padding': 'paddingOf',
    'viewInsets': 'viewInsetsOf',
    'viewPadding': 'viewPaddingOf',
    'devicePixelRatio': 'devicePixelRatioOf',
    'textScaler': 'textScalerOf',
    'platformBrightness': 'platformBrightnessOf',
    'orientation': 'orientationOf',
    'alwaysUse24HourFormat': 'alwaysUse24HourFormatOf',
    'accessibleNavigation': 'accessibleNavigationOf',
    'invertColors': 'invertColorsOf',
    'highContrast': 'highContrastOf',
    'disableAnimations': 'disableAnimationsOf',
    'boldText': 'boldTextOf',
    'navigationMode': 'navigationModeOf',
    'gestureSettings': 'gestureSettingsOf',
    'displayFeatures': 'displayFeaturesOf',
    'supportsShowingSystemContextMenu': 'supportsShowingSystemContextMenuOf',
  };

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final target = node.target;
    if (target is! MethodInvocation) {
      return;
    }
    final lookupMethod = target.methodName.name;
    if (lookupMethod != 'of' && lookupMethod != 'maybeOf') {
      return;
    }
    final enclosing = target.methodName.element?.enclosingElement;
    if (!isFromFlutterOrUi(enclosing) || enclosing?.name != 'MediaQuery') {
      return;
    }
    final prop = node.propertyName.name;
    final replacement = _dedicatedMethods[prop];
    if (replacement == null) {
      return;
    }
    final suggested = lookupMethod == 'maybeOf'
        ? 'maybe${replacement[0].toUpperCase()}${replacement.substring(1)}'
        : replacement;
    rule.reportAtNode(node, arguments: [prop, suggested]);
  }
}
