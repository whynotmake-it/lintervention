// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:lintervention/src/rules/avoid_direct_collection_equality.dart';
import 'package:lintervention/src/rules/avoid_non_null_assertion.dart';
import 'package:lintervention/src/rules/exported_api_docs.dart';
import 'package:lintervention/src/rules/no_cast_from_untyped.dart';
import 'package:lintervention/src/rules/no_default_on_closed_type.dart';
import 'package:lintervention/src/rules/no_dynamic.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExportedApiDocsTest);
    defineReflectiveTests(NoDefaultOnClosedTypeTest);
    defineReflectiveTests(NoDynamicTest);
    defineReflectiveTests(NoCastFromUntypedTest);
    defineReflectiveTests(AvoidNonNullAssertionTest);
    defineReflectiveTests(AvoidDirectCollectionEqualityTest);
  });
}

@reflectiveTest
class ExportedApiDocsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = ExportedApiDocs();
    super.setUp();
  }

  Future<void> test_unexported_src_file_requires_no_docs() async {
    final srcFile = newFile('$testPackageLibPath/src/internal.dart', '''
class InternalHelper {
  void doWork() {}
}
''');

    await assertNoDiagnosticsInFile(srcFile.path);
  }

  Future<void> test_exported_src_file_requires_docs() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/api.dart' show Exported;
''');
    final srcFile = newFile('$testPackageLibPath/src/api.dart', '''
class Exported {
  void run() {}

  @override
  String toString() => 'Exported';

  void _private() {}
}

class NotExported {
  void helper() {}
}
''');

    await assertDiagnosticsInFile(srcFile.path, [
      lint(6, 8),
      lint(24, 3),
    ]);
  }

  Future<void> test_documented_exported_api_passes() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/api.dart';
''');
    final srcFile = newFile('$testPackageLibPath/src/api.dart', '''
/// Public API.
class Exported {
  /// Runs the operation.
  void run() {}
}
''');

    await assertNoDiagnosticsInFile(srcFile.path);
  }

  Future<void> test_paired_getter_setter_and_override_accessors_pass() async {
    newFile('$testPackageLibPath/pkg.dart', '''
export 'src/api.dart';
''');
    final srcFile = newFile('$testPackageLibPath/src/api.dart', '''
/// Base contract.
abstract class Base {
  /// Value property.
  int get value;
  set value(int v);
}

/// Concrete implementation.
abstract final class Impl extends Base {
  int _count = 0;

  /// Current count.
  int get count => _count;
  set count(int v) => _count = v;

  @override
  int get value => _count;

  @override
  set value(int v) => _count = v;
}
''');

    await assertNoDiagnosticsInFile(srcFile.path);
  }
}

@reflectiveTest
class NoDefaultOnClosedTypeTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoDefaultOnClosedType();
    super.setUp();
  }

  Future<void> test_exhaustive_enum_and_sealed_switches_pass() async {
    await assertNoDiagnostics('''
enum Status { ok, error }

sealed class Result {}
class Success extends Result {}
class Failure extends Result {}

int f(Status s, Result r) {
  final a = switch (s) {
    Status.ok => 1,
    Status.error => 2,
  };
  switch (r) {
    case Success():
      return a;
    case Failure():
      return 0;
  }
}
''');
  }

  Future<void> test_default_and_wildcard_on_enum_and_sealed_flagged() async {
    await assertDiagnostics(
      '''
enum Status { ok, error }

sealed class Result {}
class Success extends Result {}
class Failure extends Result {}

int f(Status s, Result r) {
  final a = switch (s) {
    Status.ok => 1,
    _ => 0,
  };
  switch (r) {
    case Success():
      return a;
    default:
      return 0;
  }
}
''',
      [
        lint(192, 1),
        lint(260, 7),
      ],
    );
  }

  Future<void> test_wildcard_on_non_closed_type_allowed() async {
    await assertNoDiagnostics('''
abstract class OpenBase {}

int f(int x, OpenBase o) {
  final a = switch (x) {
    1 => 10,
    _ => 0,
  };
  switch (o) {
    default:
      return a;
  }
}
''');
  }

  Future<void> test_typed_and_guarded_wildcards_and_nullable_enum() async {
    await assertDiagnostics(
      '''
enum Status { ok, error }

sealed class Result {}
class Success extends Result {}
class Failure extends Result {}

int f(Status? s, Result r, bool flag) {
  final a = switch (r) {
    Success _ => 1,
    Failure _ => 2,
  };
  final b = switch (s) {
    Status.ok => 1,
    Status.error => 2,
    null => 0,
  };
  final c = switch (s) {
    Status.ok => 1,
    _ when flag => 2,
    _ => 3,
  };
  return a + b + c;
}
''',
      [lint(384, 1)],
    );
  }
}

@reflectiveTest
class NoDynamicTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoDynamic();
    super.setUp();
  }

  Future<void> test_explicit_dynamic_flagged() async {
    await assertDiagnostics(
      '''
dynamic value = 1;
Map<String, dynamic> map = {};
''',
      [
        lint(0, 7),
        lint(31, 7),
      ],
    );
  }

  Future<void> test_object_nullable_allowed() async {
    await assertNoDiagnostics('''
Object? value = 1;
Map<String, Object?> map = {};
''');
  }

  Future<void> test_override_signature_allowed_but_body_flagged() async {
    await assertDiagnostics(
      '''
abstract class Base {
  void handle(Object? payload);
}

class Impl extends Base {
  @override
  void handle(dynamic payload) {
    dynamic local = payload;
    print(local);
  }
}
''',
      [lint(132, 7)],
    );
  }
}

@reflectiveTest
class NoCastFromUntypedTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = NoCastFromUntyped();
    super.setUp();
  }

  Future<void> test_cast_from_object_and_list_cast_flagged() async {
    await assertDiagnostics(
      '''
String f(Object? raw, List<Object?> items) {
  final list = items as List<String>;
  return (raw as String) + list.first;
}
''',
      [
        lint(60, 21),
        lint(93, 13),
      ],
    );
  }

  Future<void> test_pattern_matching_and_typed_downcast_allowed() async {
    await assertNoDiagnostics('''
sealed class Animal {}
class Dog extends Animal {}

String f<T extends num>(Object? raw, Animal animal, num n, T t) {
  final i = n as int;
  final ti = t as int;
  if (raw case final String s) {
    final dog = animal as Dog;
    return s + dog.toString() + i.toString() + ti.toString();
  }
  return '';
}
''');
  }
}

@reflectiveTest
class AvoidNonNullAssertionTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidNonNullAssertion();
    super.setUp();
  }

  Future<void> test_bang_operator_flagged() async {
    await assertDiagnostics(
      '''
int f(String? s) => s!.length;
''',
      [lint(21, 1)],
    );
  }

  Future<void> test_null_check_allowed() async {
    await assertNoDiagnostics('''
int f(String? s) => s?.length ?? 0;
''');
  }
}

@reflectiveTest
class AvoidDirectCollectionEqualityTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidDirectCollectionEquality();
    super.setUp();
  }

  Future<void> test_collection_equality_flagged() async {
    await assertDiagnostics(
      '''
bool same(List<int> a, List<int> b, Map<String, int> m1, Map<String, int> m2) {
  return a == b || m1 != m2;
}
''',
      [
        lint(89, 6),
        lint(99, 8),
      ],
    );
  }

  Future<void> test_null_comparison_and_identical_allowed() async {
    await assertNoDiagnostics('''
class ValueList {
  @override
  bool operator ==(Object other) => true;

  @override
  int get hashCode => 0;
}

bool check(List<int>? a, List<int>? b, ValueList v1, ValueList v2) {
  return a == null || null == b || identical(a, b) || v1 == v2 || v1 == [1];
}
''');
  }
}
