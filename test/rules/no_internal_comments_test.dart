// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:lintervention/src/rules/no_internal_comments.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(NoInternalCommentsTest);
  });
}

@reflectiveTest
class NoInternalCommentsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoInternalComments();
    super.setUp();
  }

  Future<void> test_public_lib_allows_public_api_docs() async {
    await assertNoDiagnostics('''
/// Public library docs.
library;

/// Public class.
class PublicClass {
  /// Public constructor.
  PublicClass();

  /// Public named constructor.
  PublicClass.named();

  /// Public field.
  final int value = 1;

  /// Public method.
  void run() {}
}

/// Public mixin.
mixin PublicMixin {
  /// Public mixin method.
  void help() {}
}

/// Public enum.
enum PublicEnum {
  /// First value.
  first;

  /// Enum method.
  String label() => name;
}

/// Public extension.
extension PublicExtension on int {
  /// Extension method.
  int doubled() => this * 2;
}

/// Public extension type.
extension type PublicId(int value) {
  /// Extension type method.
  bool get isValid => value > 0;
}

/// Public typedef.
typedef PublicCallback = void Function();

/// Public function.
void publicFunction() {}

/// Public top-level variable.
const publicConstant = 42;
''');
  }

  Future<void> test_public_lib_flags_non_doc_comments_and_private_docs() async {
    await assertDiagnostics(
      '''
// implementation note
/// Public class.
class PublicClass {
  /// Private constructor doc.
  PublicClass._();

  /// Private field doc.
  final int _secret = 0;

  /// Private method doc.
  void _helper() {
    // workaround
    /// inline doc in body
    return;
  }
}

/// Private class doc.
class _PrivateClass {}

/// Unnamed extension doc.
extension on int {}
''',
      [
        lint(0, 22),
        lint(63, 28),
        lint(114, 22),
        lint(165, 23),
        lint(212, 40),
        lint(272, 22),
        lint(319, 26),
      ],
    );
  }

  Future<void> test_unexported_src_file_flags_public_type_docs() async {
    final srcFile = newFile('$testPackageLibPath/src/internal.dart', '''
/// Internal helper class.
class InternalHelper {
  /// Internal method.
  void doWork() {}
}
''');

    await assertDiagnosticsInFile(srcFile.path, [
      lint(0, 26),
      lint(52, 20),
    ]);
  }

  Future<void> test_exported_src_file_allows_public_api_docs() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/public_api.dart';
''');
    final srcFile = newFile('$testPackageLibPath/src/public_api.dart', '''
/// Exported class.
class ExportedClass {
  /// Exported method.
  void call() {}

  /// Private helper.
  void _private() {}
}
''');

    await assertDiagnosticsInFile(srcFile.path, [
      lint(85, 19),
    ]);
  }

  Future<void> test_src_file_library_directive_doc_flagged() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/public_api.dart';
''');
    final srcFile = newFile('$testPackageLibPath/src/public_api.dart', '''
/// Internal library doc.
library;

/// Exported class.
class ExportedClass {}
''');

    await assertDiagnosticsInFile(srcFile.path, [
      lint(0, 25),
    ]);
  }

  Future<void> test_exported_src_file_respects_show_combinator() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/mixed.dart' show Exported;
''');
    final srcFile = newFile('$testPackageLibPath/src/mixed.dart', '''
/// Exported class.
class Exported {
  /// Exported method.
  void ok() {}
}

/// Not exported class.
class NotExported {
  /// Not exported method.
  void nope() {}
}
''');

    await assertDiagnosticsInFile(srcFile.path, [
      lint(78, 23),
      lint(124, 24),
    ]);
  }

  Future<void> test_exported_src_file_respects_hide_combinator() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/mixed.dart' hide Hidden;
''');
    final srcFile = newFile('$testPackageLibPath/src/mixed.dart', '''
/// Visible class.
class Visible {}

/// Hidden class.
class Hidden {}
''');

    await assertDiagnosticsInFile(srcFile.path, [
      lint(37, 17),
    ]);
  }

  Future<void> test_transitive_export_with_combinators() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/barrel.dart' hide Second;
''');
    newFile('$testPackageLibPath/src/barrel.dart', '''
export 'impl.dart' show First, Second;
''');
    final implFile = newFile('$testPackageLibPath/src/impl.dart', '''
/// First class.
class First {}

/// Second class.
class Second {}

/// Third class.
class Third {}
''');

    await assertDiagnosticsInFile(implFile.path, [
      lint(33, 17),
      lint(68, 16),
    ]);
  }

  Future<void> test_package_uri_export() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'package:test/src/api.dart';
''');
    final apiFile = newFile('$testPackageLibPath/src/api.dart', '''
/// Exported via package URI.
class Api {}
''');

    await assertNoDiagnosticsInFile(apiFile.path);
  }

  Future<void> test_part_of_exported_src_file() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/main_lib.dart';
''');
    newFile('$testPackageLibPath/src/main_lib.dart', '''
part 'part_file.dart';
''');
    final partFile = newFile('$testPackageLibPath/src/part_file.dart', '''
part of 'main_lib.dart';

/// Exported via part file.
class PartExported {}
''');

    await assertNoDiagnosticsInFile(partFile.path);
  }

  Future<void> test_test_directory_flags_all_comments() async {
    final testFile = newFile('$testPackageRootPath/test/foo_test.dart', '''
/// Doc comment in test file.
class TestHelper {}

// regular comment
void main() {}
''');

    await assertDiagnosticsInFile(testFile.path, [
      lint(0, 29),
      lint(51, 18),
    ]);
  }

  Future<void> test_exempt_directives_allowed() async {
    final srcFile = newFile('$testPackageLibPath/src/internal.dart', '''
// ignore_for_file: unused_element
// coverage:ignore-file

void _internal() {
  // ignore: unused_local_variable
  final x = 1;
}
''');

    await assertNoDiagnosticsInFile(srcFile.path);
  }

  Future<void> test_circular_exports_terminate() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/a.dart';
''');
    newFile('$testPackageLibPath/src/a.dart', '''
export 'b.dart';
''');
    final bFile = newFile('$testPackageLibPath/src/b.dart', '''
export 'a.dart';

/// Exported through a cycle.
class Cyclic {}
''');

    await assertNoDiagnosticsInFile(bFile.path);
  }

  Future<void> test_conflicting_show_and_hide_exports_union() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/api.dart' show Foo;
export 'src/api.dart' hide Foo, Baz;
''');
    final apiFile = newFile('$testPackageLibPath/src/api.dart', '''
/// Shown by first export.
class Foo {}

/// Allowed by second export.
class Bar {}

/// Hidden by both exports.
class Baz {}
''');

    await assertDiagnosticsInFile(apiFile.path, [
      lint(85, 27),
    ]);
  }

  Future<void> test_conditional_export_allows_docs() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/stub.dart' if (dart.library.io) 'src/io.dart';
''');
    newFile('$testPackageLibPath/src/stub.dart', '''
class PlatformImpl {}
''');
    final ioFile = newFile('$testPackageLibPath/src/io.dart', '''
/// IO implementation.
class PlatformImpl {}
''');

    await assertNoDiagnosticsInFile(ioFile.path);
  }

  Future<void> test_modern_declarations_and_doc_code_fence() async {
    await assertNoDiagnostics('''
/// A mixin class with code example:
/// ```dart
/// // comment inside doc example
/// final x = MixinModel();
/// ```
mixin class MixinModel {}

/// An abstract final class.
abstract final class SealedLike {}
''');
  }
}
