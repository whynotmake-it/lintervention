import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:lintervention/src/exported_api.dart';

class ExportedApiDocs extends AnalysisRule {
  new()
    : super(
        name: ruleName,
        description:
            'Require documentation comments on exported public API '
            'declarations without requiring them on internal lib/src/ code.',
      );

  static const ruleName = 'exported_api_docs';

  static const LintCode code = LintCode(
    ruleName,
    'Exported public API declaration is missing a documentation comment.',
    correctionMessage:
        'Add a concise /// doc comment describing its public contract, or keep '
        'the declaration internal (unexported in lib/src/).',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addCompilationUnit(this, _ExportedApiDocsVisitor(this, context));
  }
}

class _ExportedApiDocsVisitor extends SimpleAstVisitor<void> {
  new(this.rule, this.context);

  final ExportedApiDocs rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final exportedApi = ExportedApi.resolve(context);

    final documentedTopLevelAccessors = <String>{
      for (final declaration in node.declarations)
        if (declaration is FunctionDeclaration &&
            (declaration.isGetter || declaration.isSetter) &&
            declaration.documentationComment != null)
          declaration.name.lexeme,
    };

    for (final declaration in node.declarations) {
      switch (declaration) {
        case ClassDeclaration():
          final nameToken = declaration.namePart.typeName;
          if (exportedApi.isExported(nameToken.lexeme)) {
            _checkDoc(declaration.documentationComment, nameToken);
            _checkBodyMembers(declaration.body);
          }
        case MixinDeclaration():
          if (exportedApi.isExported(declaration.name.lexeme)) {
            _checkDoc(declaration.documentationComment, declaration.name);
            _checkBodyMembers(declaration.body);
          }
        case EnumDeclaration():
          final nameToken = declaration.namePart.typeName;
          if (exportedApi.isExported(nameToken.lexeme)) {
            _checkDoc(declaration.documentationComment, nameToken);
            if (declaration.body case final BlockEnumBody body) {
              for (final constant in body.constants) {
                if (!constant.name.lexeme.startsWith('_')) {
                  _checkDoc(constant.documentationComment, constant.name);
                }
              }
              _checkMembers(body.members);
            }
          }
        case ExtensionDeclaration():
          final nameToken = declaration.name;
          if (nameToken != null && exportedApi.isExported(nameToken.lexeme)) {
            _checkDoc(declaration.documentationComment, nameToken);
            _checkBodyMembers(declaration.body);
          }
        case ExtensionTypeDeclaration():
          final nameToken = declaration.namePart.typeName;
          if (exportedApi.isExported(nameToken.lexeme)) {
            _checkDoc(declaration.documentationComment, nameToken);
            _checkBodyMembers(declaration.body);
          }
        case ClassTypeAlias():
          if (exportedApi.isExported(declaration.name.lexeme)) {
            _checkDoc(declaration.documentationComment, declaration.name);
          }
        case GenericTypeAlias():
          if (exportedApi.isExported(declaration.name.lexeme)) {
            _checkDoc(declaration.documentationComment, declaration.name);
          }
        case FunctionTypeAlias():
          if (exportedApi.isExported(declaration.name.lexeme)) {
            _checkDoc(declaration.documentationComment, declaration.name);
          }
        case FunctionDeclaration():
          if (exportedApi.isExported(declaration.name.lexeme)) {
            if ((declaration.isGetter || declaration.isSetter) &&
                documentedTopLevelAccessors.contains(declaration.name.lexeme)) {
              break;
            }
            _checkDoc(declaration.documentationComment, declaration.name);
          }
        case TopLevelVariableDeclaration():
          for (final variable in declaration.variables.variables) {
            if (exportedApi.isExported(variable.name.lexeme)) {
              _checkDoc(declaration.documentationComment, variable.name);
              break;
            }
          }
      }
    }
  }

  void _checkBodyMembers(ClassBody body) {
    if (body case final BlockClassBody blockBody) {
      _checkMembers(blockBody.members);
    }
  }

  void _checkMembers(NodeList<ClassMember> members) {
    final documentedAccessors = <String>{
      for (final member in members)
        if (member is MethodDeclaration &&
            (member.isGetter || member.isSetter) &&
            member.documentationComment != null)
          member.name.lexeme,
    };

    for (final member in members) {
      if (_hasOverrideAnnotation(member.metadata)) {
        continue;
      }
      switch (member) {
        case ConstructorDeclaration():
          final name = member.name;
          if (name == null) {
            _checkDoc(
              member.documentationComment,
              member.newKeyword ??
                  member.typeName?.beginToken ??
                  member.beginToken,
            );
          } else if (!name.lexeme.startsWith('_')) {
            _checkDoc(member.documentationComment, name);
          }
        case MethodDeclaration():
          if (!member.name.lexeme.startsWith('_')) {
            if ((member.isGetter || member.isSetter) &&
                documentedAccessors.contains(member.name.lexeme)) {
              break;
            }
            _checkDoc(member.documentationComment, member.name);
          }
        case FieldDeclaration():
          for (final variable in member.fields.variables) {
            if (!variable.name.lexeme.startsWith('_')) {
              _checkDoc(member.documentationComment, variable.name);
              break;
            }
          }
        case PrimaryConstructorBody():
          break;
      }
    }
  }

  void _checkDoc(Comment? docComment, Token token) {
    if (docComment == null) {
      rule.reportAtToken(token);
    }
  }
}

bool _hasOverrideAnnotation(NodeList<Annotation> metadata) {
  return metadata.any(
    (annotation) =>
        annotation.name.name == 'override' ||
        annotation.name.name.endsWith('.override'),
  );
}
