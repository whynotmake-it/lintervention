import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class PreferHeroine extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow Flutter Hero and HeroController in favor of Heroine '
            'and HeroineController from package:heroine.',
      );

  static const ruleName = 'prefer_heroine';

  static const LintCode code = LintCode(
    ruleName,
    "{0} uses Flutter's legacy Hero transition instead of spring-driven "
    'Heroine transitions.',
    correctionMessage:
        'Use {1} from package:heroine/heroine.dart for spring-based, '
        'interruptible shared-element transitions.',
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
    registry.addInstanceCreationExpression(this, _PreferHeroineVisitor(this));
  }
}

class _PreferHeroineVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final PreferHeroine rule;

  static const _replacements = <String, String>{
    'Hero': 'Heroine',
    'HeroController': 'HeroineController',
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
}
