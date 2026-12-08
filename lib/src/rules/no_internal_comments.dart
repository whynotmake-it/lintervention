import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/comment_utils.dart';
import 'package:lintervention/src/exported_api.dart';

class NoInternalComments extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Disallow comments except doc comments on exported public API '
            'declarations and standard Dart directives.',
      );

  static const ruleName = 'no_internal_comments';

  static const LintCode code = LintCode(
    ruleName,
    'Only doc comments on exported public API declarations are allowed.',
    correctionMessage:
        'Remove this comment. Do not justify workarounds in internal comments; '
        'fix the underlying issue or extract a self-explanatory name instead.',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addCompilationUnit(
      this,
      _NoInternalCommentsVisitor(this, context),
    );
  }
}

class _NoInternalCommentsVisitor extends SimpleAstVisitor<void> {
  new(this.rule, this.context);

  final NoInternalComments rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final exportedApi = ExportedApi.resolve(context);
    final allowedOffsets = _collectAllowedDocCommentOffsets(node, exportedApi);

    for (final range in findDisallowedCommentRanges(
      node,
      allowedCommentOffsets: allowedOffsets,
    )) {
      rule.reportAtOffset(range.offset, range.length);
    }
  }
}

Set<int> _collectAllowedDocCommentOffsets(
  CompilationUnit unit,
  ExportedApi exportedApi,
) {
  final allowedOffsets = <int>{};

  if (exportedApi.isPublicEntrypointLibrary) {
    for (final directive in unit.directives) {
      if (directive is LibraryDirective) {
        _allowComment(directive.documentationComment, allowedOffsets);
      }
    }
  }

  for (final declaration in unit.declarations) {
    switch (declaration) {
      case ClassDeclaration():
        if (exportedApi.isExported(declaration.namePart.typeName.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
          _collectBodyMemberDocComments(declaration.body, allowedOffsets);
        }
      case MixinDeclaration():
        if (exportedApi.isExported(declaration.name.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
          _collectBodyMemberDocComments(declaration.body, allowedOffsets);
        }
      case EnumDeclaration():
        if (exportedApi.isExported(declaration.namePart.typeName.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
          if (declaration.body case final BlockEnumBody body) {
            for (final constant in body.constants) {
              if (!constant.name.lexeme.startsWith('_')) {
                _allowComment(constant.documentationComment, allowedOffsets);
              }
            }
            _collectPublicMemberDocComments(body.members, allowedOffsets);
          }
        }
      case ExtensionDeclaration():
        final name = declaration.name?.lexeme;
        if (name != null && exportedApi.isExported(name)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
          _collectBodyMemberDocComments(declaration.body, allowedOffsets);
        }
      case ExtensionTypeDeclaration():
        if (exportedApi.isExported(declaration.namePart.typeName.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
          _collectBodyMemberDocComments(declaration.body, allowedOffsets);
        }
      case ClassTypeAlias():
        if (exportedApi.isExported(declaration.name.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
        }
      case GenericTypeAlias():
        if (exportedApi.isExported(declaration.name.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
        }
      case FunctionTypeAlias():
        if (exportedApi.isExported(declaration.name.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
        }
      case FunctionDeclaration():
        if (exportedApi.isExported(declaration.name.lexeme)) {
          _allowComment(declaration.documentationComment, allowedOffsets);
        }
      case TopLevelVariableDeclaration():
        if (declaration.variables.variables.any(
          (variable) => exportedApi.isExported(variable.name.lexeme),
        )) {
          _allowComment(declaration.documentationComment, allowedOffsets);
        }
    }
  }

  return allowedOffsets;
}

void _collectBodyMemberDocComments(ClassBody body, Set<int> allowedOffsets) {
  if (body case final BlockClassBody blockBody) {
    _collectPublicMemberDocComments(blockBody.members, allowedOffsets);
  }
}

void _collectPublicMemberDocComments(
  NodeList<ClassMember> members,
  Set<int> allowedOffsets,
) {
  for (final member in members) {
    switch (member) {
      case ConstructorDeclaration():
        final name = member.name?.lexeme;
        if (name == null || !name.startsWith('_')) {
          _allowComment(member.documentationComment, allowedOffsets);
        }
      case PrimaryConstructorBody():
        final name = member.declaration?.constructorName?.name.lexeme;
        if (name == null || !name.startsWith('_')) {
          _allowComment(member.documentationComment, allowedOffsets);
        }
      case MethodDeclaration():
        if (!member.name.lexeme.startsWith('_')) {
          _allowComment(member.documentationComment, allowedOffsets);
        }
      case FieldDeclaration():
        if (member.fields.variables.any(
          (variable) => !variable.name.lexeme.startsWith('_'),
        )) {
          _allowComment(member.documentationComment, allowedOffsets);
        }
    }
  }
}

void _allowComment(Comment? comment, Set<int> allowedOffsets) {
  if (comment == null) {
    return;
  }
  for (final token in comment.tokens) {
    allowedOffsets.add(token.offset);
  }
}
