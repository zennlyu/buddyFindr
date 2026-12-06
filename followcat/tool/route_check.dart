// ============================================================================
// route_check.dart — the FRoute table must stay consistent and alive
// ============================================================================
// Guards three failure modes that used to exist:
//   1. a route constant nobody navigates to (dead screen),
//   2. two constants sharing one path,
//   3. a FRouteDef entry whose name is not a declared constant (or vice versa).

import 'dart:io';

final _constRe = RegExp(r"static const String (\w+) = '([^']*)';");
final _pageRe = RegExp(r'FRouteDef\(\s*name:\s*(\w+)');

void main() {
  final routeFile = File('lib/util/f_route.dart');
  final source = routeFile.readAsStringSync();

  final paths = <String, String>{};
  final duplicates = <String>[];
  for (final m in _constRe.allMatches(source)) {
    final name = m.group(1)!;
    final path = m.group(2)!;
    if (paths.containsKey(path)) {
      duplicates.add('$path (${paths[path]}, $name)');
    }
    paths[path] = name;
  }

  final pages = _pageRe.allMatches(source).map((m) => m.group(1)!).toSet();
  final declared = paths.values.toSet();

  // Calls live in pages/logic, not in f_route.dart itself.
  final callers = StringBuffer();
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.replaceAll(r'\', '/') == 'lib/util/f_route.dart') continue;
    callers.write(entity.readAsStringSync());
    callers.write('\n');
  }
  final callerSource = callers.toString();
  final referenced = <String>{};
  for (final name in declared) {
    final pattern = RegExp(r'FRoute\.' + RegExp.escape(name) + r'\b');
    if (pattern.hasMatch(callerSource)) referenced.add(name);
  }

  final problems = <String>[];
  for (final d in duplicates) {
    problems.add('duplicate path: $d');
  }
  for (final name in declared) {
    if (!pages.contains(name)) problems.add('no FRouteDef for $name');
  }
  for (final name in pages) {
    if (!declared.contains(name)) problems.add('FRouteDef uses unknown $name');
  }
  for (final name in declared) {
    if (!referenced.contains(name)) problems.add('route $name has no caller');
  }

  if (problems.isEmpty) {
    stdout.writeln(
        'route_check: OK (${declared.length} routes, ${pages.length} pages)');
    return;
  }
  stderr.writeln('route_check: ${problems.length} problem(s):');
  for (final p in problems) {
    stderr.writeln('  $p');
  }
  exit(1);
}
