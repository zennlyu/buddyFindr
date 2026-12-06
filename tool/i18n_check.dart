// ============================================================================
// i18n_check.dart — every literal '...'.tr key must exist in both locales
// ============================================================================
// Indirect usage (keys passed through widgets/variables) is intentionally not
// checked; only direct `.tr` call sites are authoritative.

import 'dart:io';

final _keyLine = RegExp(r"^\s*'((?:[^'\\]|\\.)*)':", multiLine: true);
final _trCall = RegExp(r"'((?:[^'\\]|\\.)*)'\.tr\b");

void main() {
  final source = File('lib/common/language.dart').readAsStringSync();
  final enStart = source.indexOf("'en_US': {");
  final zhStart = source.indexOf("'zh_CN': {");
  if (enStart < 0 || zhStart < 0) {
    stderr.writeln('i18n_check: en_US or zh_CN map missing');
    exit(1);
  }
  Set<String> keysIn(String text) => _keyLine
      .allMatches(text)
      .map((m) => m.group(1)!)
      .where((k) => k != 'en_US' && k != 'zh_CN')
      .toSet();
  final en = keysIn(source.substring(enStart, zhStart));
  final zh = keysIn(source.substring(zhStart));

  final used = <String>{};
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.endsWith('lib/common/language.dart')) continue;
    for (final m in _trCall.allMatches(entity.readAsStringSync())) {
      used.add(m.group(1)!);
    }
  }

  final problems = <String>[
    for (final key in used.difference(en)) 'missing en_US key: $key',
    for (final key in used.difference(zh)) 'missing zh_CN key: $key',
    for (final key in en.difference(zh)) 'extra en_US key: $key',
    for (final key in zh.difference(en)) 'extra zh_CN key: $key',
  ];
  if (problems.isEmpty) {
    stdout.writeln(
        'i18n_check: OK (${en.length} keys, all .tr call sites covered)');
    return;
  }
  stderr.writeln('i18n_check: ${problems.length} problem(s):');
  for (final p in problems) {
    stderr.writeln('  $p');
  }
  exit(1);
}
