// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:lintervention/src/rules/always_remove_listener.dart';
import 'package:lintervention/src/rules/avoid_conditional_hooks.dart';
import 'package:lintervention/src/rules/avoid_disposing_late_fields.dart';
import 'package:lintervention/src/rules/avoid_frame_deferral.dart';
import 'package:lintervention/src/rules/avoid_future_and_stream_builders.dart';
import 'package:lintervention/src/rules/avoid_gesture_detector_for_tap.dart';
import 'package:lintervention/src/rules/avoid_heavy_blur.dart';
import 'package:lintervention/src/rules/avoid_inherited_widget_in_initstate.dart';
import 'package:lintervention/src/rules/avoid_mounted_in_setstate.dart';
import 'package:lintervention/src/rules/avoid_shrink_wrap_in_lists.dart';
import 'package:lintervention/src/rules/avoid_unremovable_callbacks_in_listeners.dart';
import 'package:lintervention/src/rules/dispose_fields.dart';
import 'package:lintervention/src/rules/prefer_heroine.dart';
import 'package:lintervention/src/rules/prefer_motor_animations.dart';
import 'package:lintervention/src/rules/prefer_superellipse_shapes.dart';
import 'package:lintervention/src/rules/require_debug_label.dart';
import 'package:lintervention/src/rules/use_dedicated_media_query_methods.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidFrameDeferralTest);
    defineReflectiveTests(AvoidFutureAndStreamBuildersTest);
    defineReflectiveTests(DisposeFieldsTest);
    defineReflectiveTests(AvoidDisposingLateFieldsTest);
    defineReflectiveTests(AlwaysRemoveListenerTest);
    defineReflectiveTests(AvoidUnremovableCallbacksInListenersTest);
    defineReflectiveTests(AvoidMountedInSetStateTest);
    defineReflectiveTests(AvoidInheritedWidgetInInitStateTest);
    defineReflectiveTests(AvoidShrinkWrapInListsTest);
    defineReflectiveTests(UseDedicatedMediaQueryMethodsTest);
    defineReflectiveTests(AvoidConditionalHooksTest);
    defineReflectiveTests(PreferSuperellipseShapesTest);
    defineReflectiveTests(PreferMotorAnimationsTest);
    defineReflectiveTests(PreferHeroineTest);
    defineReflectiveTests(AvoidHeavyBlurTest);
    defineReflectiveTests(AvoidGestureDetectorForTapTest);
    defineReflectiveTests(RequireDebugLabelTest);
  });
}

const _flutterStub = '''
class BuildContext {
  bool get mounted => true;
  T? dependOnInheritedWidgetOfExactType<T>() => null;
}

class Widget {}

class Padding extends Widget {
  Padding({Widget? child});
}

abstract class StatefulWidget extends Widget {}

abstract class State<T extends StatefulWidget> {
  T get widget => throw UnimplementedError();
  BuildContext get context => BuildContext();
  bool get mounted => true;
  void initState() {}
  void didChangeDependencies() {}
  void dispose() {}
  void setState(void Function() fn) {}
  Widget build(BuildContext context);
}

class ChangeNotifier {
  void addListener(void Function() listener) {}
  void removeListener(void Function() listener) {}
  void dispose() {}
}

class TextEditingController extends ChangeNotifier {}

class RenderObject {
  void performLayout() {}
}

class RenderBox extends RenderObject {}

class NavigatorState extends State<StatefulWidget> {
  @override
  Widget build(BuildContext context) => Widget();
}

class Navigator {
  static NavigatorState of(BuildContext context) => NavigatorState();
}

class Route<T> {
  void dispose() {}
}

class ModalRoute<T> extends Route<T> {
  static ModalRoute<Object?>? of(BuildContext context) => null;
}

class SchedulerBinding {
  void addPostFrameCallback(void Function(Duration) cb, {String debugLabel = 'callback'}) {}
  Future<T> scheduleTask<T>(T Function() task, int priority, {String? debugLabel}) =>
      throw UnimplementedError();
  void scheduleFrameCallback(void Function(Duration) cb) {}
  void scheduleFrame() {}
  Future<void> get endOfFrame => Future.value();
}

class WidgetsBinding extends SchedulerBinding {
  static final instance = WidgetsBinding();
}

class Theme {
  static Object of(BuildContext context) => Object();
}

class MediaQueryData {
  Object get size => Object();
  Object get padding => Object();
  MediaQueryData copyWith({Object? size}) => this;
}

class MediaQuery {
  static MediaQueryData of(BuildContext context) => MediaQueryData();
  static MediaQueryData? maybeOf(BuildContext context) => MediaQueryData();
  static Object sizeOf(BuildContext context) => Object();
  static Object? maybePaddingOf(BuildContext context) => Object();
}

class FutureBuilder<T> extends Widget {
  FutureBuilder({Future<T>? future, required Widget Function(BuildContext, Object?) builder});
}

class StreamBuilder<T> extends Widget {
  StreamBuilder({Stream<T>? stream, required Widget Function(BuildContext, Object?) builder});
}

class ListView extends Widget {
  ListView({bool shrinkWrap = false});
}

class BorderRadius {
  static BorderRadius circular(double r) => BorderRadius();
}

class BoxDecoration {
  BoxDecoration({Object? color, BorderRadius? borderRadius});
}

class RoundedRectangleBorder {
  RoundedRectangleBorder({BorderRadius? borderRadius});
}

class RoundedSuperellipseBorder {
  RoundedSuperellipseBorder({BorderRadius? borderRadius});
}

class ClipRRect extends Widget {
  ClipRRect({BorderRadius? borderRadius, Widget? child});
}

class ClipRSuperellipse extends Widget {
  ClipRSuperellipse({BorderRadius? borderRadius, Widget? child});
}

class RRect {
  const RRect.fromLTRBR(double l, double t, double r, double b, double rad);
}

class Canvas {
  void drawRRect(RRect rrect) {}
  void clipRRect(RRect rrect) {}
}

class AnimationController {
  AnimationController({String? debugLabel});
  AnimationController.unbounded({String? debugLabel});
}

class Key {}

class GlobalKey<T extends State<StatefulWidget>> extends Key {
  factory GlobalKey({String? debugLabel}) => throw UnimplementedError();
}

class FocusNode {
  FocusNode({String? debugLabel});
}

class Ticker {
  Ticker(void Function(Duration) onTick, {String? debugLabel});
}

class ScrollController {
  ScrollController({String? debugLabel});
}

Future<R> compute<M, R>(R Function(M) callback, M message, {String? debugLabel}) =>
    throw UnimplementedError();

class AnimatedContainer extends Widget {
  AnimatedContainer({required Duration duration});
}

class AnimatedOpacity extends Widget {
  AnimatedOpacity({required double opacity, required Duration duration});
}

class AnimatedSwitcher extends Widget {
  AnimatedSwitcher({required Duration duration});
}

class TweenAnimationBuilder<T> extends Widget {
  TweenAnimationBuilder({required Duration duration});
}

class Hero extends Widget {
  Hero({required Object tag, required Widget child});
}

class HeroController {
  HeroController();
}

class ImageFilter {
  ImageFilter.blur({double sigmaX = 0, double sigmaY = 0});
}

class FontWeight {
  static const w100 = FontWeight._();
  static const w200 = FontWeight._();
  static const w300 = FontWeight._();
  static const w400 = FontWeight._();
  const FontWeight._();
}

class TextStyle {
  const TextStyle({double? fontSize, FontWeight? fontWeight});
}

class GestureDetector extends Widget {
  GestureDetector({
    void Function()? onTap,
    void Function(Object)? onPanUpdate,
    Widget? child,
  });
}

class Semantics extends Widget {
  Semantics({bool? button, Widget? child});
}

class FocusableActionDetector extends Widget {
  FocusableActionDetector({Widget? child});
}
''';

void _addFlutterStub(AnalysisRuleTest test) {
  test.newPackage('flutter').addFile('lib/widgets.dart', _flutterStub);
}

@reflectiveTest
class AvoidFrameDeferralTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidFrameDeferral();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_frame_deferral_calls_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

Future<void> f() async {
  WidgetsBinding.instance.addPostFrameCallback((_) {});
  await WidgetsBinding.instance.endOfFrame;
}
''',
      [
        lint(67, 52),
        lint(129, 34),
      ],
    );
  }

  Future<void> test_microtasks_and_zero_delays_in_state_flagged() async {
    await assertDiagnostics(
      '''
import 'dart:async';

import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {});
    Future(() {});
    Future<void>.delayed(Duration.zero);
    Future<void>.delayed(const Duration());
    Timer.run(() {});
    Timer(Duration.zero, () {});
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [
        lint(205, 23),
        lint(234, 13),
        lint(253, 35),
        lint(294, 38),
        lint(338, 16),
        lint(360, 27),
      ],
    );
  }

  Future<void> test_microtask_in_render_object_flagged() async {
    await assertDiagnostics(
      '''
import 'dart:async';

import 'package:flutter/widgets.dart';

class _RenderMeasure extends RenderBox {
  @override
  void performLayout() {
    Timer.run(() {});
  }
}
''',
      [lint(144, 16)],
    );
  }

  Future<void> test_microtasks_outside_state_and_real_delays_allowed() async {
    await assertNoDiagnostics('''
import 'dart:async';

import 'package:flutter/widgets.dart';

void helper() {
  Future.microtask(() {});
  Timer.run(() {});
}

class Service {
  void start() => Future<void>.delayed(Duration.zero);
}

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 1));
    Future.value(1);
    Timer(const Duration(milliseconds: 250), () {});
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }

  Future<void> test_non_flutter_scheduler_binding_allowed() async {
    await assertNoDiagnostics('''
class SchedulerBinding {
  void scheduleFrame() {}
  Future<void> get endOfFrame => Future.value();
}

Future<void> f(SchedulerBinding b) async {
  b.scheduleFrame();
  await b.endOfFrame;
}
''');
  }

  Future<void> test_test_directory_ignored() async {
    final file = newFile(
      '$testPackageRootPath/test/fixture_test.dart',
      '''
import 'dart:async';

import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  @override
  void initState() {
    super.initState();
    Timer.run(() {});
  }

  @override
  Widget build(BuildContext context) => Widget();
}

Future<void> f() async {
  WidgetsBinding.instance.addPostFrameCallback((_) {}, debugLabel: 'probe');
  WidgetsBinding.instance.scheduleFrame();
  await WidgetsBinding.instance.endOfFrame;
}
''',
    );
    await assertNoDiagnosticsInFile(file.path);
  }
}

@reflectiveTest
class DisposeFieldsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = DisposeFields();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_undisposed_field_flagged_and_disposed_passes() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  final _leaked = TextEditingController();
  final _cleaned = TextEditingController();

  @override
  void dispose() {
    _cleaned.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(131, 7)],
    );
  }

  Future<void> test_cascade_nullable_helper_and_borrowed_fields_pass() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {
  final TextEditingController external = TextEditingController();
  final TextEditingController? optional = null;
}

class _MyState extends State<MyWidget> {
  final _cascaded = TextEditingController();
  TextEditingController? _nullable;
  final _viaHelper = TextEditingController();
  late final _borrowed = widget.external;
  late TextEditingController _fallback;

  @override
  void initState() {
    super.initState();
    _nullable = TextEditingController();
    _fallback = widget.optional ?? TextEditingController();
  }

  void _cleanup() {
    _viaHelper.dispose();
  }

  @override
  void dispose() {
    _cascaded..dispose();
    _nullable?.dispose();
    _cleanup();
    if (widget.optional == null) {
      _fallback.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }

  Future<void> test_framework_owned_and_context_lookups_pass() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

class Container {
  void dispose() {}
}

class Scope {
  static Container containerOf(BuildContext context, {bool listen = true}) =>
      Container();
}

extension on BuildContext {
  Container read() => Container();
}

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  NavigatorState? _navigator;
  Route<Object?>? _route;
  late final Container _container = Scope.containerOf(context, listen: false);
  late final Container _read = context.read();

  @override
  void didChangeDependencies() {
    _navigator = Navigator.of(context);
    _route = ModalRoute.of(context);
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }

  Future<void> test_context_free_factory_still_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class Container {
  void dispose() {}
}

Container create() => Container();

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  final Container _owned = create();

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(218, 6)],
    );
  }

  Future<void> test_non_flutter_state_class_ignored() async {
    await assertNoDiagnostics('''
class Disposable {
  void dispose() {}
}

class State {}

class CustomState extends State {
  final _d = Disposable();
}
''');
  }
}

@reflectiveTest
class AvoidDisposingLateFieldsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidDisposingLateFields();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_disposing_late_field_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  late final TextEditingController _controller;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(207, 21)],
    );
  }

  Future<void> test_initialized_late_allowed_and_cascade_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  late final _initialized = TextEditingController();
  late TextEditingController _uninitialized;

  @override
  void dispose() {
    _initialized.dispose();
    _uninitialized..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(299, 11)],
    );
  }

  Future<void> test_late_field_always_assigned_in_init_state_allowed() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  late TextEditingController _controller;
  late TextEditingController _other;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    this._other = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _other.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }

  Future<void>
  test_late_field_conditionally_assigned_in_init_state_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  late TextEditingController _conditional;
  late TextEditingController _afterReturn;

  @override
  void initState() {
    super.initState();
    if (mounted) {
      _conditional = TextEditingController();
    }
    if (!mounted) return;
    _afterReturn = TextEditingController();
  }

  @override
  void dispose() {
    _conditional.dispose();
    _afterReturn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(447, 22), lint(475, 22)],
    );
  }
}

@reflectiveTest
class AlwaysRemoveListenerTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AlwaysRemoveListener();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_unremoved_listener_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {
  final ChangeNotifier notifier = ChangeNotifier();
}

class _MyState extends State<MyWidget> {
  void _onChange() {}

  @override
  void initState() {
    super.initState();
    widget.notifier.addListener(_onChange);
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(259, 38)],
    );
  }

  Future<void> test_removed_listener_passes() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {
  final ChangeNotifier notifier = ChangeNotifier();
}

class _MyState extends State<MyWidget> {
  void _onChange() {}

  @override
  void initState() {
    super.initState();
    widget.notifier.addListener(_onChange);
  }

  @override
  void dispose() {
    widget.notifier.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }

  Future<void> test_helper_and_cascade_removal_passes() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {
  final ChangeNotifier first = ChangeNotifier();
  final ChangeNotifier second = ChangeNotifier();
}

class _MyState extends State<MyWidget> {
  void _onChange() {}

  @override
  void initState() {
    super.initState();
    widget.first.addListener(_onChange);
    widget.second..addListener(_onChange);
  }

  void _detach() {
    widget.first.removeListener(_onChange);
  }

  @override
  void dispose() {
    _detach();
    widget.second..removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }
}

@reflectiveTest
class AvoidUnremovableCallbacksInListenersTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidUnremovableCallbacksInListeners();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_inline_closure_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

void f(ChangeNotifier n) {
  n.addListener(() {});
}
''',
      [lint(83, 5)],
    );
  }

  Future<void> test_disposer_returning_add_listener_allowed() async {
    await assertNoDiagnostics('''
class EventBus {
  void Function() addListener(void Function() cb) => () {};
}

void f(EventBus bus) {
  final cancel = bus.addListener(() {});
  cancel();
}
''');
  }

  Future<void> test_test_directory_ignored() async {
    final file = newFile(
      '$testPackageRootPath/test/fixture_test.dart',
      '''
import 'package:flutter/widgets.dart';

void f(ChangeNotifier notifier) {
  var calls = 0;
  notifier.addListener(() => calls++);
}
''',
    );
    await assertNoDiagnosticsInFile(file.path);
  }
}

@reflectiveTest
class AvoidFutureAndStreamBuildersTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidFutureAndStreamBuilders();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_future_and_stream_builders_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

Widget a(Future<int> f) => FutureBuilder(
  future: f,
  builder: (c, s) => Widget(),
);

Widget b(Stream<int> s) => StreamBuilder(
  stream: s,
  builder: (c, snap) => Widget(),
);
''',
      [
        lint(67, 13),
        lint(157, 13),
      ],
    );
  }

  Future<void> test_non_flutter_builders_allowed() async {
    await assertNoDiagnostics('''
class FutureBuilder {}
class StreamBuilder {}

final a = FutureBuilder();
final b = StreamBuilder();
''');
  }
}

@reflectiveTest
class AvoidMountedInSetStateTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidMountedInSetState();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_mounted_inside_set_state_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  void update() {
    setState(() {
      if (!mounted) return;
    });
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(170, 7)],
    );
  }

  Future<void> test_other_mounted_and_local_mounted_allowed() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

class Other {
  bool get mounted => true;
}

class CustomStore {
  bool get mounted => true;
  void setState(void Function() fn) => fn();
  void run() {
    setState(() {
      if (!mounted) return;
    });
  }
}

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  void update(Other other) {
    if (!mounted) return;
    setState(() {
      final mounted = other.mounted;
      if (mounted) {}
    });
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }
}

@reflectiveTest
class AvoidInheritedWidgetInInitStateTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidInheritedWidgetInInitState();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_inherited_lookup_in_init_state_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  @override
  void initState() {
    super.initState();
    Theme.of(context);
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''',
      [lint(183, 17)],
    );
  }

  Future<void> test_non_inherited_of_callbacks_and_helpers_allowed() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

String titleOf(BuildContext context) => 'ok';

class Provider {
  static Object of(BuildContext context, {bool listen = true}) => Object();
}

class MyWidget extends StatefulWidget {}

class _MyState extends State<MyWidget> {
  String _labelOf(BuildContext context) => 'ok';

  @override
  void initState() {
    super.initState();
    List.of([1, 2]);
    Set.of({1});
    Map.of({'a': 1});
    _labelOf(context);
    titleOf(context);
    Provider.of(context, listen: false);
    void callback() {
      Theme.of(context);
    }
    callback;
  }

  @override
  Widget build(BuildContext context) => Widget();
}
''');
  }
}

@reflectiveTest
class AvoidShrinkWrapInListsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidShrinkWrapInLists();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_shrink_wrap_true_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

Widget bad() => ListView(shrinkWrap: true);
Widget good() => ListView(shrinkWrap: false);
''',
      [lint(65, 16)],
    );
  }

  Future<void> test_non_flutter_list_view_allowed() async {
    await assertNoDiagnostics('''
class ListView {
  ListView({bool shrinkWrap = false});
}

final ok = ListView(shrinkWrap: true);
''');
  }
}

@reflectiveTest
class UseDedicatedMediaQueryMethodsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = UseDedicatedMediaQueryMethods();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_media_query_of_property_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

Object? f(BuildContext context) {
  final a = MediaQuery.of(context).size;
  final b = MediaQuery.maybeOf(context)?.padding;
  final c = MediaQuery.sizeOf(context);
  return (a, b, c);
}
''',
      [
        lint(86, 27),
        lint(127, 36),
      ],
    );
  }

  Future<void> test_copy_with_and_non_flutter_media_query_allowed() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart' as flutter;

class Data {
  Object get size => Object();
}

class MediaQuery {
  static Data of(Object ctx) => Data();
}

Object f(flutter.BuildContext context) {
  final copied = flutter.MediaQuery.of(context).copyWith();
  final custom = MediaQuery.of(context).size;
  return (copied, custom);
}
''');
  }
}

@reflectiveTest
class AvoidConditionalHooksTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidConditionalHooks();
    super.setUp();
  }

  Future<void> test_conditional_and_post_return_hooks_flagged() async {
    await assertDiagnostics(
      '''
int useState(int initial) => initial;

class MyWidget {
  Object build(bool cond) {
    final ok = useState(0);
    if (cond) {
      final bad1 = useState(1);
      return bad1;
    }
    final bad2 = useState(2);
    return ok + bad2;
  }
}
''',
      [
        lint(147, 11),
        lint(202, 11),
      ],
    );
  }

  Future<void> test_unconditional_lhs_allowed_and_rhs_or_loops_flagged() async {
    await assertDiagnostics(
      '''
int? useNullable() => null;
bool useFlag() => true;
void useEffect(void Function() cb, List<Object?> keys) {}

void helperOutsideBuild(bool cond) {
  if (cond) {
    useFlag();
  }
}

class MyWidget {
  Object build(bool cond, int? cached) {
    final a = useNullable() ?? 0;
    final b = useFlag() && cond;
    final c = useFlag() ? 1 : 2;
    useEffect(() {
      if (cond) {
        return;
      }
    }, []);
    final afterClosure = useFlag();
    final badRhs = cached ?? useNullable();
    for (var i = 0; i < 2; i++) {
      useFlag();
    }
    return (a, b, c, afterClosure, badRhs);
  }
}
''',
      [
        lint(480, 13),
        lint(535, 9),
      ],
    );
  }
}

@reflectiveTest
class PreferSuperellipseShapesTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = PreferSuperellipseShapes();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_rounded_rectangles_flagged_and_superellipses_pass() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

void paint(Canvas canvas, RRect rrect) {
  canvas.drawRRect(rrect);
  canvas.clipRRect(rrect);
}

final d1 = BoxDecoration(borderRadius: BorderRadius.circular(8));
final d2 = BoxDecoration(color: 0);
final d3 = BoxDecoration(borderRadius: null);
final r1 = const RRect.fromLTRBR(0, 0, 10, 10, 4);
final b1 = RoundedRectangleBorder();
final b2 = RoundedSuperellipseBorder();
final c1 = ClipRRect();
final c2 = ClipRSuperellipse();
''',
      [
        lint(66, 5),
        lint(90, 9),
        lint(117, 9),
        lint(163, 38),
        lint(303, 15),
        lint(348, 22),
        lint(425, 9),
      ],
    );
  }

  Future<void> test_non_flutter_shapes_and_draw_rrect_allowed() async {
    await assertNoDiagnostics('''
class BoxDecoration {
  BoxDecoration({Object? borderRadius});
}

class RRect {}

class CustomPainter {
  void drawRRect(RRect r) {}
}

void f(CustomPainter p) {
  final d = BoxDecoration(borderRadius: 8);
  final r = RRect();
  p.drawRRect(r);
  print(d);
}
''');
  }
}

@reflectiveTest
class PreferMotorAnimationsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = PreferMotorAnimations();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_animation_controller_and_animated_widgets_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

class Demo {
  late AnimationController controller;

  void init() {
    controller = AnimationController();
  }

  Widget build() {
    AnimatedContainer(duration: Duration.zero);
    AnimatedOpacity(opacity: 1, duration: Duration.zero);
    AnimatedSwitcher(duration: Duration.zero);
    return TweenAnimationBuilder<double>(duration: Duration.zero);
  }
}
''',
      [
        lint(126, 19),
        lint(177, 17),
        lint(225, 15),
        lint(283, 16),
        lint(337, 29),
      ],
    );
  }

  Future<void> test_borrowed_controller_type_annotations_allowed() async {
    await assertNoDiagnostics('''
import 'package:flutter/widgets.dart';

abstract class Route {
  AnimationController? get controller;

  AnimationController get swipeController => controller ?? fallback();

  AnimationController fallback();
}
''');
  }

  Future<void> test_non_flutter_animation_classes_allowed() async {
    await assertNoDiagnostics('''
class AnimationController {}
class AnimatedContainer {}

final AnimationController c = AnimationController();
final w = AnimatedContainer();
''');
  }

  Future<void> test_test_directory_ignored() async {
    final file = newFile(
      '$testPackageRootPath/test/fixture_test.dart',
      '''
import 'package:flutter/widgets.dart';

final controller = AnimationController();
''',
    );
    await assertNoDiagnosticsInFile(file.path);
  }
}

@reflectiveTest
class PreferHeroineTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = PreferHeroine();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_hero_and_hero_controller_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

final controller = HeroController();
final widget = Hero(tag: 'avatar', child: Widget());
''',
      [
        lint(59, 14),
        lint(92, 4),
      ],
    );
  }

  Future<void> test_non_flutter_hero_class_allowed() async {
    await assertNoDiagnostics('''
class Hero {
  final String name;
  Hero(this.name);
}

final protagonist = Hero('Link');
''');
  }

  Future<void> test_test_directory_ignored() async {
    final file = newFile(
      '$testPackageRootPath/test/fixture_test.dart',
      '''
import 'package:flutter/widgets.dart';

final hero = Hero(tag: 'a', child: Widget());
final heroController = HeroController();
''',
    );
    await assertNoDiagnosticsInFile(file.path);
  }
}

@reflectiveTest
class AvoidHeavyBlurTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidHeavyBlur();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_heavy_blur_flagged_and_light_blur_passes() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

final bad = ImageFilter.blur(sigmaX: 24, sigmaY: 30.5);
final ok = ImageFilter.blur(sigmaX: 20, sigmaY: 12);
''',
      [
        lint(69, 10),
        lint(81, 12),
      ],
    );
  }

  Future<void> test_non_flutter_image_filter_allowed() async {
    await assertNoDiagnostics('''
class ImageFilter {
  ImageFilter.blur({double sigmaX = 0, double sigmaY = 0});
}

final custom = ImageFilter.blur(sigmaX: 50);
''');
  }
}

@reflectiveTest
class AvoidGestureDetectorForTapTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidGestureDetectorForTap();
    _addFlutterStub(this);
    super.setUp();
  }

  Future<void> test_bare_tap_gesture_detector_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

Widget bad() => GestureDetector(onTap: () {}, child: Widget());
Widget okDrag() => GestureDetector(onPanUpdate: (_) {}, child: Widget());
Widget okNullTap() => GestureDetector(onTap: null, child: Widget());
Widget okSemantics() => Semantics(
  button: true,
  child: GestureDetector(onTap: () {}, child: Widget()),
);
Widget okNestedSemantics() => Semantics(
  button: true,
  child: Padding(
    child: GestureDetector(onTap: () {}, child: Widget()),
  ),
);
Widget okFocusable() => FocusableActionDetector(
  child: Padding(
    child: GestureDetector(onTap: () {}, child: Widget()),
  ),
);
''',
      [lint(56, 15)],
    );
  }

  Future<void> test_non_flutter_gesture_detector_allowed() async {
    await assertNoDiagnostics('''
class GestureDetector {
  GestureDetector({void Function()? onTap});
}

final custom = GestureDetector(onTap: () {});
''');
  }
}

@reflectiveTest
class RequireDebugLabelTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = RequireDebugLabel();
    _addFlutterStub(this);
    newPackage('flutter_hooks').addFile('lib/flutter_hooks.dart', '''
import 'package:flutter/widgets.dart';

FocusNode useFocusNode({String? debugLabel}) => FocusNode();
T useMemoized<T>(T Function() valueBuilder) => valueBuilder();
''');
    super.setUp();
  }

  Future<void> test_unlabeled_flutter_objects_flagged() async {
    await assertDiagnostics(
      '''
import 'package:flutter/widgets.dart';

final key = GlobalKey();
final typedKey = GlobalKey<State<StatefulWidget>>();
final focus = FocusNode(debugLabel: '');
final ticker = Ticker((_) {}, debugLabel: null);
''',
      [
        lint(52, 9),
        lint(82, 32),
        lint(132, 9),
        lint(174, 6),
      ],
    );
  }

  Future<void> test_unlabeled_callbacks_tasks_and_isolates_flagged() async {
    await assertDiagnostics(
      '''
import 'dart:isolate';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

int _double(int value) => value * 2;

Future<void> f() async {
  // ignore: lintervention/avoid_frame_deferral
  WidgetsBinding.instance.addPostFrameCallback((_) {});
  await WidgetsBinding.instance.scheduleTask(() {}, 0);
  await compute(_double, 1);
  await Isolate.spawnUri(Uri(), [], null);
  useFocusNode();
}
''',
      [
        lint(252, 20),
        lint(314, 12),
        lint(346, 7),
        lint(383, 8),
        lint(412, 12),
      ],
    );
  }

  Future<void> test_labeled_and_unrelated_calls_allowed() async {
    await assertNoDiagnostics('''
import 'dart:isolate';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

const _label = 'search';

int _double(int value) => value * 2;

final key = GlobalKey(debugLabel: 'checkoutForm');
final focus = FocusNode(debugLabel: _label);
final ticker = Ticker((_) {}, debugLabel: 'feed \$_label');
final scroll = ScrollController();
final controller = AnimationController.unbounded();
final memo = useMemoized(() => 1);

Future<void> f() async {
  WidgetsBinding.instance.addPostFrameCallback((_) {}, debugLabel: 'scrollToEnd');
  await compute(_double, 1, debugLabel: 'double');
  await Isolate.spawnUri(Uri(), [], null, debugName: 'parseFeed');
  useFocusNode(debugLabel: 'search');
}
''');
  }

  Future<void> test_non_flutter_lookalikes_allowed() async {
    await assertNoDiagnostics('''
class GlobalKey {
  GlobalKey();
}

class FocusNode {
  FocusNode();
}

void compute(int value) {}

final key = GlobalKey();
final focus = FocusNode();
void f() => compute(1);
''');
  }

  Future<void> test_test_directory_ignored() async {
    final file = newFile(
      '$testPackageRootPath/test/fixture_test.dart',
      '''
import 'package:flutter/widgets.dart';

final key = GlobalKey();
final focus = FocusNode();
''',
    );
    await assertNoDiagnosticsInFile(file.path);
  }
}
