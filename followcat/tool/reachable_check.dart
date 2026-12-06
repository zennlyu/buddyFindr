// ============================================================================
// reachable_check.dart — every lib/**/*.dart file must be reachable from main
// ============================================================================
// Dead routes/pages accumulate silently because the route table imports them.
// This walk starts at lib/main.dart and follows import/export/part directives;
// any file left unreachable is dead code and fails CI.

import 'dart:io';

final _directive = RegExp(r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
    multiLine: true);

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((f) => f.path.replaceAll(r'\', '/'))
      .toSet();

  final graph = <String, Set<String>>{};
  for (final file in files) {
    final source = File(file).readAsStringSync();
    final targets = <String>{};
    for (final m in _directive.allMatches(source)) {
      final uri = m.group(1)!;
      String? target;
      if (uri.startsWith('package:followcat/')) {
        target = 'lib/${uri.substring('package:followcat/'.length)}';
      } else if (!uri.startsWith('package:') && !uri.startsWith('dart:')) {
        final dir = file.substring(0, file.lastIndexOf('/'));
        target = _normalize('$dir/$uri');
      }
      if (target != null && files.contains(target)) targets.add(target);
    }
    graph[file] = targets;
  }

  final seen = <String>{};
  final queue = <String>['lib/main.dart'];
  while (queue.isNotEmpty) {
    final file = queue.removeLast();
    if (!seen.add(file)) continue;
    queue.addAll(graph[file] ?? const {});
  }

  final unreachable = files.difference(seen).toList()..sort();
  if (unreachable.isEmpty) {
    stdout.writeln(
        'reachable_check: OK (${files.length} files reachable from main.dart)');
    return;
  }
  stderr.writeln('reachable_check: ${unreachable.length} unreachable file(s):');
  for (final file in unreachable) {
    stderr.writeln('  $file');
  }
  exit(1);
}

String _normalize(String path) {
  final parts = <String>[];
  for (final part in path.split('/')) {
    if (part == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (part != '.' && part.isNotEmpty) {
      parts.add(part);
    }
  }
  return parts.join('/');
}
