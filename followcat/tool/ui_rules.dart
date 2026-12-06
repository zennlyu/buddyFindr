// ============================================================================
// ui_rules.dart — ratchets for UI text and color tokens
// ============================================================================
// Run: dart run tool/ui_rules.dart
// Update intentionally (and review the diff): dart run tool/ui_rules.dart --update
//
// Rules
//   1. Hardcoded CJK in string literals outside common/language.dart must not
//      increase. New UI copy belongs in the translation table.
//   2. Raw colors (Color(0x..), Colors.x, Color.fromARGB) outside
//      common/f_color.dart and common/theme.dart must not increase. New UI uses
//      the design tokens.
//   3. print() calls must not increase. Debug output belongs in AppLog/debugPrint
//      (and must not leak credentials).
//
// Baselines live in tool/baselines/*.json and only ever shrink.
// ============================================================================

import 'dart:convert';
import 'dart:io';

const _cjk = r'[\u4e00-\u9fff]';
final _stringLiteral = RegExp(r"""('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")""");
final _cjkRe = RegExp(_cjk);
final _colorRe = RegExp(r'Color\(0x|Colors\.[a-zA-Z]|Color\.fromARGB');
final _printRe = RegExp(r'\bprint\(');

const _i18nBaseline = 'tool/baselines/i18n.json';
const _colorBaseline = 'tool/baselines/colors.json';
const _printBaseline = 'tool/baselines/prints.json';

Map<String, int> scanCjk() {
  final counts = <String, int>{};
  for (final file in _dartFiles()) {
    if (file.path.endsWith('lib/common/language.dart')) continue;
    var total = 0;
    for (final line in file.readAsLinesSync()) {
      final trimmed = line.trimLeft();
      if (trimmed.startsWith('//')) continue;
      for (final match in _stringLiteral.allMatches(line)) {
        total += _cjkRe.allMatches(match.group(0)!).length;
      }
    }
    if (total > 0) counts[_relative(file)] = total;
  }
  return counts;
}

Map<String, int> scanColors() {
  final counts = <String, int>{};
  for (final file in _dartFiles()) {
    final rel = _relative(file);
    if (rel.endsWith('lib/common/f_color.dart') ||
        rel.endsWith('lib/common/theme.dart')) {
      continue;
    }
    final n = _colorRe.allMatches(file.readAsStringSync()).length;
    if (n > 0) counts[rel] = n;
  }
  return counts;
}

Map<String, int> scanPrints() {
  final counts = <String, int>{};
  for (final file in _dartFiles()) {
    var total = 0;
    for (final line in file.readAsLinesSync()) {
      if (line.trimLeft().startsWith('//')) continue;
      total += _printRe.allMatches(line).length;
    }
    if (total > 0) counts[_relative(file)] = total;
  }
  return counts;
}

Iterable<File> _dartFiles() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart'));

String _relative(File f) => f.path.replaceAll('\\', '/');

Map<String, int> _load(String path) {
  final file = File(path);
  if (!file.existsSync()) return {};
  final raw = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return raw.map((k, v) => MapEntry(k, v as int));
}

void _save(String path, Map<String, int> counts) {
  final sorted = Map.fromEntries(
      counts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
  File(path).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(sorted)}\n');
}

void _compare(
    String label, Map<String, int> current, Map<String, int> baseline) {
  final problems = <String>[];
  current.forEach((file, count) {
    final allowed = baseline[file] ?? 0;
    if (count > allowed) {
      problems.add('NEW $label: $file ($count > $allowed)');
    }
  });
  baseline.forEach((file, allowed) {
    final count = current[file] ?? 0;
    if (count < allowed) {
      problems.add(
          'STALE baseline $label: $file ($count < $allowed) — run --update');
    }
  });
  if (problems.isNotEmpty) {
    stderr.writeln('ui_rules: ${problems.length} $label problem(s)');
    for (final p in problems) {
      stderr.writeln('  $p');
    }
    exitCode = 1;
  } else {
    stdout.writeln(
        'ui_rules: $label OK (${current.values.fold<int>(0, (a, b) => a + b)} occurrences)');
  }
}

void main(List<String> args) {
  final update = args.contains('--update');
  final cjk = scanCjk();
  final colors = scanColors();
  final prints = scanPrints();
  if (update) {
    _save(_i18nBaseline, cjk);
    _save(_colorBaseline, colors);
    _save(_printBaseline, prints);
    stdout.writeln('ui_rules: baselines updated');
    return;
  }
  _compare('i18n', cjk, _load(_i18nBaseline));
  _compare('colors', colors, _load(_colorBaseline));
  _compare('prints', prints, _load(_printBaseline));
}
