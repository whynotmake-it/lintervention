import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/file_system/file_system.dart';

class ExportedApi {
  const new _(
    this._filters, {
    required this.isPublicEntrypointLibrary,
  });

  const new none() : isPublicEntrypointLibrary = false, _filters = const [];

  const new allPublic({required this.isPublicEntrypointLibrary})
    : _filters = const [ExportFilter.all];

  factory resolve(RuleContext context) {
    if (!context.isInLibDir) {
      return const ExportedApi.none();
    }

    final package = context.package;
    if (package == null) {
      return const ExportedApi.none();
    }

    final libFolder = package.root.getFolder('lib');
    if (!libFolder.exists) {
      return const ExportedApi.none();
    }

    final definingFile = context.definingUnit.file;
    if (!libFolder.contains(definingFile.path)) {
      return const ExportedApi.none();
    }

    final srcFolder = libFolder.getFolder('src');
    if (!srcFolder.contains(definingFile.path)) {
      return const ExportedApi.allPublic(isPublicEntrypointLibrary: true);
    }

    final packageName = _resolvePackageName(context);
    final filters = _collectExportFiltersForTarget(
      libFolder: libFolder,
      srcFolder: srcFolder,
      targetPath: definingFile.path,
      packageName: packageName,
    );

    if (filters.isEmpty) {
      return const ExportedApi.none();
    }

    return ExportedApi._(
      filters,
      isPublicEntrypointLibrary: false,
    );
  }

  final bool isPublicEntrypointLibrary;
  final List<ExportFilter> _filters;

  bool isExported(String name) {
    if (name.startsWith('_')) {
      return false;
    }
    return _filters.any((filter) => filter.allows(name));
  }
}

class ExportFilter {
  const new _({
    required this.shown,
    required this.hidden,
  });

  factory show(Set<String> names) =>
      ExportFilter._(shown: names, hidden: const {});

  factory hide(Set<String> names) => ExportFilter._(shown: null, hidden: names);

  static const all = ExportFilter._(shown: null, hidden: {});

  final Set<String>? shown;
  final Set<String> hidden;

  bool get isEmpty => shown != null && shown!.isEmpty;

  bool allows(String name) {
    final shown = this.shown;
    if (shown != null) {
      return shown.contains(name);
    }
    return !hidden.contains(name);
  }

  ExportFilter intersect(ExportFilter other) {
    final thisShown = shown;
    final otherShown = other.shown;

    if (thisShown == null && otherShown == null) {
      return ExportFilter.hide({...hidden, ...other.hidden});
    }
    if (thisShown != null && otherShown != null) {
      return ExportFilter.show(thisShown.intersection(otherShown));
    }
    if (thisShown != null) {
      return ExportFilter.show(thisShown.difference(other.hidden));
    }
    return ExportFilter.show(otherShown!.difference(hidden));
  }

  bool subsumes(ExportFilter other) {
    final thisShown = shown;
    final otherShown = other.shown;

    if (thisShown == null && otherShown == null) {
      return other.hidden.containsAll(hidden);
    }
    if (thisShown == null && otherShown != null) {
      return otherShown.intersection(hidden).isEmpty;
    }
    if (thisShown != null && otherShown != null) {
      return thisShown.containsAll(otherShown);
    }
    return false;
  }
}

String? _resolvePackageName(RuleContext context) {
  final uri = context.libraryElement?.uri;
  if (uri != null && uri.isScheme('package') && uri.pathSegments.isNotEmpty) {
    return uri.pathSegments.first;
  }
  return null;
}

List<ExportFilter> _collectExportFiltersForTarget({
  required Folder libFolder,
  required Folder srcFolder,
  required String targetPath,
  required String? packageName,
}) {
  final publicFiles = <File>[];
  _collectPublicDartFiles(libFolder, srcFolder: srcFolder, output: publicFiles);

  final visitedByPath = <String, List<ExportFilter>>{};
  final queue = <(File, ExportFilter)>[
    for (final file in publicFiles) (file, ExportFilter.all),
  ];

  while (queue.isNotEmpty) {
    final (currentFile, currentFilter) = queue.removeLast();
    final existing = visitedByPath.putIfAbsent(currentFile.path, () => []);
    if (existing.any((filter) => filter.subsumes(currentFilter))) {
      continue;
    }
    existing.add(currentFilter);

    if (!currentFile.exists) {
      continue;
    }

    final String content;
    try {
      content = currentFile.readAsStringSync();
    } on FileSystemException {
      continue;
    }

    if (!content.contains('export')) {
      continue;
    }

    final parsed = parseString(content: content, throwIfDiagnostics: false);
    for (final directive in parsed.unit.directives) {
      if (directive is! ExportDirective) {
        continue;
      }

      final uris = <String>[
        if (directive.uri.stringValue case final u? when u.isNotEmpty) u,
        for (final config in directive.configurations)
          if (config.uri.stringValue case final u? when u.isNotEmpty) u,
      ];
      if (uris.isEmpty) {
        continue;
      }

      var edgeFilter = ExportFilter.all;
      for (final combinator in directive.combinators) {
        if (combinator is ShowCombinator) {
          edgeFilter = edgeFilter.intersect(
            ExportFilter.show({
              for (final name in combinator.shownNames) name.name,
            }),
          );
        } else if (combinator is HideCombinator) {
          edgeFilter = edgeFilter.intersect(
            ExportFilter.hide({
              for (final name in combinator.hiddenNames) name.name,
            }),
          );
        }
      }

      final combined = currentFilter.intersect(edgeFilter);
      if (combined.isEmpty) {
        continue;
      }

      for (final uriString in uris) {
        final targetFile = _resolveExportFile(
          uriString: uriString,
          fromFile: currentFile,
          libFolder: libFolder,
          packageName: packageName,
        );
        if (targetFile != null) {
          queue.add((targetFile, combined));
        }
      }
    }
  }

  return visitedByPath[targetPath] ?? const [];
}

void _collectPublicDartFiles(
  Folder folder, {
  required Folder srcFolder,
  required List<File> output,
}) {
  if (!folder.exists) {
    return;
  }
  for (final child in folder.getChildren()) {
    if (child is Folder) {
      if (child.path == srcFolder.path) {
        continue;
      }
      _collectPublicDartFiles(child, srcFolder: srcFolder, output: output);
    } else if (child is File && child.path.endsWith('.dart')) {
      output.add(child);
    }
  }
}

File? _resolveExportFile({
  required String uriString,
  required File fromFile,
  required Folder libFolder,
  required String? packageName,
}) {
  final pathContext = libFolder.provider.pathContext;

  if (uriString.startsWith('package:')) {
    if (packageName == null) {
      return null;
    }
    final prefix = 'package:$packageName/';
    if (!uriString.startsWith(prefix)) {
      return null;
    }
    final relativePath = uriString.substring(prefix.length);
    final normalized = pathContext.normalize(
      pathContext.join(libFolder.path, relativePath),
    );
    return libFolder.provider.getFile(normalized);
  }

  if (uriString.contains(':')) {
    return null;
  }

  final normalized = pathContext.normalize(
    pathContext.join(fromFile.parent.path, uriString),
  );
  return libFolder.provider.getFile(normalized);
}
