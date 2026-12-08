import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const _polishRules = {
  'avoid_gesture_detector_for_tap',
  'avoid_heavy_blur',
  'prefer_heroine',
  'prefer_motor_animations',
  'prefer_superellipse_shapes',
};

Set<String> _enabledDiagnostics(String preset) {
  final yaml = loadYaml(File('lib/$preset').readAsStringSync()) as YamlMap;
  final plugins = yaml['plugins'] as YamlMap;
  final lintervention = plugins['lintervention'] as YamlMap;
  final diagnostics = lintervention['diagnostics'] as YamlMap;
  return {
    for (final MapEntry(:key, :value) in diagnostics.entries)
      if (value == true) key as String,
  };
}

Set<String> _ruleNames() => {
  for (final file in Directory('lib/src/rules').listSync())
    if (file.path.endsWith('.dart'))
      file.uri.pathSegments.last.replaceAll('.dart', ''),
};

void main() {
  test('app_polish.yaml is app.yaml plus every polish rule', () {
    expect(
      _enabledDiagnostics('app_polish.yaml'),
      {..._enabledDiagnostics('app.yaml'), ..._polishRules},
    );
  });

  test('package_polish.yaml is package.yaml plus every polish rule', () {
    expect(
      _enabledDiagnostics('package_polish.yaml'),
      {..._enabledDiagnostics('package.yaml'), ..._polishRules},
    );
  });

  test('every rule is enabled by a polish preset', () {
    expect(
      {
        ..._enabledDiagnostics('app_polish.yaml'),
        ..._enabledDiagnostics('package_polish.yaml'),
      },
      _ruleNames(),
    );
  });

  test('base presets do not enable polish rules', () {
    for (final preset in ['app.yaml', 'package.yaml']) {
      expect(
        _enabledDiagnostics(preset).intersection(_polishRules),
        isEmpty,
        reason: preset,
      );
    }
  });
}
