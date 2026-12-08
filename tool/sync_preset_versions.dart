import 'dart:io';

final _packageVersion = RegExp(r'^version:\s*(\S+)\s*$', multiLine: true);
final _pluginVersion = RegExp(r'^(\s+version:\s*\^)\S+\s*$', multiLine: true);

Future<void> main() async {
  final match = _packageVersion.firstMatch(
    File('pubspec.yaml').readAsStringSync(),
  );
  final version = match?.group(1);
  if (version == null) {
    stderr.writeln('No version found in pubspec.yaml.');
    exitCode = 1;
    return;
  }

  final presets = [
    for (final entity in Directory('lib').listSync())
      if (entity is File && entity.path.endsWith('.yaml')) entity,
  ];
  final changed = <String>[];
  for (final preset in presets) {
    final contents = preset.readAsStringSync();
    final updated = contents.replaceAllMapped(
      _pluginVersion,
      (match) => '${match.group(1)}$version',
    );
    if (updated != contents) {
      preset.writeAsStringSync(updated);
      changed.add(preset.path);
    }
  }

  if (changed.isEmpty) {
    return;
  }
  final result = await Process.run('git', ['add', ...changed]);
  if (result.exitCode != 0) {
    stderr.write(result.stderr);
    exitCode = result.exitCode;
    return;
  }
  stdout.writeln(
    'Updated plugin version to ^$version in ${changed.join(', ')}.',
  );
}
