import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidFutureAndStreamBuilders extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow FutureBuilder and StreamBuilder widgets in favor of '
            'managing async state outside the widget tree.',
      );

  static const ruleName = 'avoid_future_and_stream_builders';

  static const LintCode code = LintCode(
    ruleName,
    '{0} couples async lifecycle to the widget tree, easily restarts on '
    'rebuilds, and complicates caching and error handling.',
    correctionMessage:
        'Manage async state outside the widget tree (e.g. with Riverpod '
        'FutureProvider/StreamProvider, a Notifier/ChangeNotifier, or '
        'explicit state management) and render synchronously from state.',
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
      _AvoidFutureAndStreamBuildersVisitor(this),
    );
  }
}

class _AvoidFutureAndStreamBuildersVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidFutureAndStreamBuilders rule;

  static const _bannedBuilders = {'FutureBuilder', 'StreamBuilder'};

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.staticType;
    if (type is! InterfaceType || !isFromFlutterOrUi(type.element)) {
      return;
    }
    final name = type.element.name;
    if (name != null && _bannedBuilders.contains(name)) {
      rule.reportAtNode(node.constructorName, arguments: [name]);
    }
  }
}
