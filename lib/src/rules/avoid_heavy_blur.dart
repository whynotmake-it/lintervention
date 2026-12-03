import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/flutter_utils.dart';

class AvoidHeavyBlur extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow ImageFilter.blur with sigmaX or sigmaY greater than '
            '20.',
      );

  static const ruleName = 'avoid_heavy_blur';
  static const maxSigma = 20.0;

  static const LintCode code = LintCode(
    ruleName,
    'Blur sigma above 20 ({0}) is expensive on the GPU and causes frame drops, '
    'especially on mobile and web.',
    correctionMessage:
        'Keep ImageFilter.blur sigmaX and sigmaY at or below 20, or pair a '
        'lighter blur with a higher-opacity translucent surface.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addInstanceCreationExpression(this, _AvoidHeavyBlurVisitor(this));
  }
}

class _AvoidHeavyBlurVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AvoidHeavyBlur rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!isFlutterType(node.staticType, 'ImageFilter') ||
        node.constructorName.name?.name != 'blur') {
      return;
    }

    for (final arg in node.argumentList.arguments) {
      if (arg is! NamedArgument) {
        continue;
      }
      final name = arg.name.lexeme;
      if (name != 'sigmaX' && name != 'sigmaY') {
        continue;
      }
      final value = _extractNumber(arg.argumentExpression);
      if (value != null && value > AvoidHeavyBlur.maxSigma) {
        rule.reportAtNode(arg, arguments: [arg.argumentExpression.toSource()]);
      }
    }
  }
}

double? _extractNumber(Expression expr) {
  if (expr is IntegerLiteral) {
    return expr.value?.toDouble();
  }
  if (expr is DoubleLiteral) {
    return expr.value;
  }
  return null;
}
