import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/comment_utils.dart';

class NoComments extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow all code comments except standard Dart directives.',
      );

  static const ruleName = 'no_comments';

  static const LintCode code = LintCode(
    ruleName,
    'Code comments are disallowed because workaround justifications propagate '
    'into future changes.',
    correctionMessage:
        'Remove the comment. If it explains a workaround, fix the underlying '
        'issue instead; if it explains complex logic, extract a well-named '
        'function or type. To ignore an exception on purpose, name it _ '
        '(e.g. on FormatException catch (_) {}) instead of commenting an '
        'empty catch block.',
  );

  @override
  bool get canUseParsedResult => true;

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addCompilationUnit(this, _NoCommentsVisitor(this));
  }
}

class _NoCommentsVisitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final NoComments rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    for (final range in findDisallowedCommentRanges(node)) {
      rule.reportAtOffset(range.offset, range.length);
    }
  }
}
