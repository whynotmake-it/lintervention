import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:analyzer/source/source_range.dart';

final _exemptDirectivePattern = RegExp(
  r'^//\s*(?:ignore(?:_for_file)?\s*:|coverage:ignore-(?:line|file|start|end)\b|@dart\s*=)',
);

bool isExemptDirectiveComment(Token comment) {
  if (comment.type != TokenType.SINGLE_LINE_COMMENT) {
    return false;
  }
  return _exemptDirectivePattern.hasMatch(comment.lexeme);
}

List<SourceRange> findDisallowedCommentRanges(
  CompilationUnit unit, {
  Set<int> allowedCommentOffsets = const {},
}) {
  final lineInfo = unit.lineInfo;
  final ranges = <SourceRange>[];

  var token = unit.beginToken;
  while (true) {
    _collectDisallowedRanges(
      token.precedingComments,
      lineInfo: lineInfo,
      allowedCommentOffsets: allowedCommentOffsets,
      ranges: ranges,
    );
    if (token.isEof) {
      break;
    }
    final next = token.next;
    if (next == null || identical(next, token)) {
      break;
    }
    token = next;
  }

  return ranges;
}

void _collectDisallowedRanges(
  Token? firstComment, {
  required LineInfo lineInfo,
  required Set<int> allowedCommentOffsets,
  required List<SourceRange> ranges,
}) {
  int? blockStart;
  int? blockEnd;
  int? blockEndLine;

  void flushBlock() {
    if (blockStart != null && blockEnd != null) {
      ranges.add(SourceRange(blockStart!, blockEnd! - blockStart!));
      blockStart = null;
      blockEnd = null;
      blockEndLine = null;
    }
  }

  for (var comment = firstComment; comment != null; comment = comment.next) {
    if (allowedCommentOffsets.contains(comment.offset) ||
        isExemptDirectiveComment(comment)) {
      flushBlock();
      continue;
    }

    if (comment.type == TokenType.SINGLE_LINE_COMMENT) {
      final line = lineInfo.getLocation(comment.offset).lineNumber;
      if (blockStart != null && blockEndLine == line - 1) {
        blockEnd = comment.end;
        blockEndLine = line;
      } else {
        flushBlock();
        blockStart = comment.offset;
        blockEnd = comment.end;
        blockEndLine = line;
      }
    } else {
      flushBlock();
      ranges.add(SourceRange(comment.offset, comment.length));
    }
  }

  flushBlock();
}
