// ============================================================================
// api_path_check.dart — one source of truth for HTTP paths
// ============================================================================
// Every '/v1/...' literal must live in lib/network/service/api_paths.dart.
// Run: dart run tool/api_path_check.dart
// ============================================================================

import 'dart:io';

final _pathLiteral = RegExp(r'''['"]/v1/''');

void main() {
  final violations = <String>[];
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.endsWith('lib/network/service/api_paths.dart'));
  for (final file in files) {
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (_pathLiteral.hasMatch(lines[i])) {
        violations.add('${file.path}:${i + 1}');
      }
    }
  }
  if (violations.isEmpty) {
    stdout.writeln('api_path_check: OK (all /v1 paths live in ApiPaths)');
    return;
  }
  stderr.writeln('api_path_check: ${violations.length} hardcoded path(s)');
  for (final v in violations) {
    stderr.writeln('  $v');
  }
  exit(1);
}
