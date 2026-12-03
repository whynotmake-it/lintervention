import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidShrinkWrapInLists extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow shrinkWrap: true in Flutter scrollable list/grid '
            'widgets.',
      );

  static const ruleName = 'avoid_shrink_wrap_in_lists';

  static const LintCode code = LintCode(
    ruleName,
    'shrinkWrap: true forces the list to measure every item eagerly, '
    'defeating lazy virtualization and causing frame jank.',
    correctionMessage:
        'Give the list bounded constraints with Expanded/Flexible inside a '
        'Flex layout, or compose scrollables in a CustomScrollView using '
        'SliverList/SliverGrid.',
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
      _AvoidShrinkWrapInListsVisitor(this),
    );
  }
}

class _AvoidShrinkWrapInListsVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidShrinkWrapInLists rule;

  static const _scrollableWidgets = {
    'ListView',
    'GridView',
    'CustomScrollView',
    'ReorderableListView',
    'AnimatedList',
  };

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!isFlutterTypeIn(node.staticType, _scrollableWidgets)) {
      return;
    }
    for (final arg in node.argumentList.arguments) {
      if (arg is NamedArgument &&
          arg.name.lexeme == 'shrinkWrap' &&
          arg.argumentExpression is BooleanLiteral &&
          (arg.argumentExpression as BooleanLiteral).value) {
        rule.reportAtNode(arg);
      }
    }
  }
}
