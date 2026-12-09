import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:lintervention/src/rules/always_remove_listener.dart';
import 'package:lintervention/src/rules/avoid_conditional_hooks.dart';
import 'package:lintervention/src/rules/avoid_direct_collection_equality.dart';
import 'package:lintervention/src/rules/avoid_disposing_late_fields.dart';
import 'package:lintervention/src/rules/avoid_frame_deferral.dart';
import 'package:lintervention/src/rules/avoid_future_and_stream_builders.dart';
import 'package:lintervention/src/rules/avoid_gesture_detector_for_tap.dart';
import 'package:lintervention/src/rules/avoid_heavy_blur.dart';
import 'package:lintervention/src/rules/avoid_inherited_widget_in_initstate.dart';
import 'package:lintervention/src/rules/avoid_mounted_in_setstate.dart';
import 'package:lintervention/src/rules/avoid_non_null_assertion.dart';
import 'package:lintervention/src/rules/avoid_shrink_wrap_in_lists.dart';
import 'package:lintervention/src/rules/avoid_unremovable_callbacks_in_listeners.dart';
import 'package:lintervention/src/rules/dispose_fields.dart';
import 'package:lintervention/src/rules/exported_api_docs.dart';
import 'package:lintervention/src/rules/no_cast_from_untyped.dart';
import 'package:lintervention/src/rules/no_comments.dart';
import 'package:lintervention/src/rules/no_default_on_closed_type.dart';
import 'package:lintervention/src/rules/no_dynamic.dart';
import 'package:lintervention/src/rules/no_internal_comments.dart';
import 'package:lintervention/src/rules/prefer_heroine.dart';
import 'package:lintervention/src/rules/prefer_motor_animations.dart';
import 'package:lintervention/src/rules/prefer_superellipse_shapes.dart';
import 'package:lintervention/src/rules/require_debug_label.dart';
import 'package:lintervention/src/rules/use_dedicated_media_query_methods.dart';

class LinterventionPlugin extends Plugin {
  @override
  String get name => 'lintervention';

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerLintRule(AlwaysRemoveListener())
      ..registerLintRule(AvoidConditionalHooks())
      ..registerLintRule(AvoidDirectCollectionEquality())
      ..registerLintRule(AvoidDisposingLateFields())
      ..registerLintRule(AvoidFrameDeferral())
      ..registerLintRule(AvoidFutureAndStreamBuilders())
      ..registerLintRule(AvoidGestureDetectorForTap())
      ..registerLintRule(AvoidHeavyBlur())
      ..registerLintRule(AvoidInheritedWidgetInInitState())
      ..registerLintRule(AvoidMountedInSetState())
      ..registerLintRule(AvoidNonNullAssertion())
      ..registerLintRule(AvoidShrinkWrapInLists())
      ..registerLintRule(AvoidUnremovableCallbacksInListeners())
      ..registerLintRule(DisposeFields())
      ..registerLintRule(ExportedApiDocs())
      ..registerLintRule(NoCastFromUntyped())
      ..registerLintRule(NoComments())
      ..registerLintRule(NoDefaultOnClosedType())
      ..registerLintRule(NoDynamic())
      ..registerLintRule(NoInternalComments())
      ..registerLintRule(PreferHeroine())
      ..registerLintRule(PreferMotorAnimations())
      ..registerLintRule(PreferSuperellipseShapes())
      ..registerLintRule(RequireDebugLabel())
      ..registerLintRule(UseDedicatedMediaQueryMethods());
  }
}
