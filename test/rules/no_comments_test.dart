// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:lintervention/src/rules/no_comments.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoCommentsTest);
  });
}

@reflectiveTest
class NoCommentsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoComments();
    super.setUp();
  }

  Future<void> test_no_comments_passes() async {
    await assertNoDiagnostics('''
class Foo {
  int value() => 42;
}
''');
  }

  Future<void> test_single_line_comment_flagged() async {
    await assertDiagnostics(
      '''
// workaround
void foo() {}
''',
      [lint(0, 13)],
    );
  }

  Future<void> test_consecutive_single_line_comments_grouped() async {
    await assertDiagnostics(
      '''
// line 1
// line 2
void foo() {}
''',
      [lint(0, 19)],
    );
  }

  Future<void> test_separated_single_line_comments_reported_separately() async {
    await assertDiagnostics(
      '''
// first

// second
void foo() {}
''',
      [lint(0, 8), lint(10, 9)],
    );
  }

  Future<void> test_block_comment_flagged() async {
    await assertDiagnostics(
      '''
/* block comment */
void foo() {}
''',
      [lint(0, 19)],
    );
  }

  Future<void> test_doc_comments_flagged() async {
    await assertDiagnostics(
      '''
/// Public doc comment.
class Foo {}
''',
      [lint(0, 23)],
    );
  }

  Future<void> test_block_doc_comment_flagged() async {
    await assertDiagnostics(
      '''
/** Block doc comment. */
class Foo {}
''',
      [lint(0, 25)],
    );
  }

  Future<void> test_trailing_comment_at_eof_flagged() async {
    await assertDiagnostics(
      '''
void foo() {}
// trailing
''',
      [lint(14, 11)],
    );
  }

  Future<void> test_inline_comment_in_body_flagged() async {
    await assertDiagnostics(
      '''
void foo() {
  // explain hack
  return;
}
''',
      [lint(15, 15)],
    );
  }

  Future<void> test_exempt_directives_allowed() async {
    await assertNoDiagnostics('''
// @dart=3.14
// ignore_for_file: unused_element
// coverage:ignore-file

void _foo() {
  // ignore: unused_local_variable
  final x = 1;
  // coverage:ignore-start
  final y = 2;
  // coverage:ignore-end
  final z = 3; // coverage:ignore-line
  print(y + z);
}
''');
  }

  Future<void> test_comment_after_exempt_directive_flagged() async {
    await assertDiagnostics(
      '''
// ignore: unused_local_variable
// workaround explanation
void foo() {}
''',
      [lint(33, 25)],
    );
  }

  Future<void> test_comment_delimiters_in_strings_allowed() async {
    await assertNoDiagnostics('''
const url = 'https://example.com /* not a comment */';
const block = """
// also not a comment
/* still a string */
""";
''');
  }

  Future<void> test_empty_file_allowed() async {
    await assertNoDiagnostics('');
  }

  Future<void> test_comment_only_file_flagged() async {
    await assertDiagnostics(
      '// only comment\n',
      [lint(0, 15)],
    );
  }
}
