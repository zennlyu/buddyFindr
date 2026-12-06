// ============================================================================
// shim_ratchet.dart — GetX shim usage may only shrink
// ============================================================================
// ADR-0004 keeps compat/getx_shim.dart as a read-only transition layer. This
// ratchet fails if the number of files importing it grows. Lower counts are
// accepted after `dart run tool/shim_ratchet.dart --update`.

import 'dart:convert';
import 'dart:io';

const _shim = 'lib/compat/getx_shim.dart';
const _baseline = 'tool/baselines/getx_importers.json';

void main(List<String> args) {
  final importers = <String>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = entity.path.replaceAll(r'\', '/');
    if (path == _shim) continue;
    if (entity.readAsStringSync().contains("compat/getx_shim.dart'")) {
      importers.add(path);
    }
  }
  importers.sort();

  final file = File(_baseline);
  final baseline = file.existsSync()
      ? (jsonDecode(file.readAsStringSync()) as Map)['importers'] as int
      : importers.length;

  if (args.contains('--update')) {
    file.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert({
          'importers': importers.length
        })}\n');
    stdout.writeln('shim_ratchet: baseline updated to ${importers.length}');
    return;
  }

  if (importers.length > baseline) {
    stderr.writeln(
        'shim_ratchet: ${importers.length} files import the GetX shim (baseline $baseline).');
    stderr.writeln('Do not add new shim usage; migrate the file instead.');
    exit(1);
  }
  if (importers.length < baseline) {
    stderr.writeln(
        'shim_ratchet: usage shrank to ${importers.length} (baseline $baseline). Run --update.');
    exit(1);
  }
  stdout.writeln('shim_ratchet: OK (${importers.length} importers)');
}
