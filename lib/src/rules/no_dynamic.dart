import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

class NoDynamic extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow explicit dynamic type annotations that bypass static '
            'type checking.',
      );

  static const ruleName = 'no_dynamic';

  static const LintCode code = LintCode(
    ruleName,
    'Explicit dynamic disables static type checking and defers type errors '
    'to runtime.',
    correctionMessage:
        'Use Object? for unknown values and narrow with pattern matching '
        '(e.g. if (value case final String s)), or use a concrete type or '
        'generic type parameter.',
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
    registry.addNamedType(this, _NoDynamicVisitor(this));
  }
}

class _NoDynamicVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final NoDynamic rule;

  @override
  void visitNamedType(NamedType node) {
    if (node.type is DynamicType &&
        node.name.lexeme == 'dynamic' &&
        !_isInOverrideSignature(node)) {
      rule.reportAtNode(node);
    }
  }
}

bool _isInOverrideSignature(NamedType node) {
  var current = node.parent;
  while (current != null) {
    if (current is FunctionBody) {
      return false;
    }
    if (current is MethodDeclaration) {
      return _hasOverride(current.metadata);
    }
    if (current is FieldDeclaration) {
      return _hasOverride(current.metadata);
    }
    current = current.parent;
  }
  return false;
}

bool _hasOverride(NodeList<Annotation> metadata) {
  return metadata.any(
    (annotation) =>
        annotation.name.name == 'override' ||
        annotation.name.name.endsWith('.override'),
  );
}
