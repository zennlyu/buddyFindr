// ============================================================================
// arch_check.dart — machine-enforced layer boundaries for the Flutter app
// ============================================================================
// Run: dart run tool/arch_check.dart
//
// The allowlist below is a RATCHET: it records violations that exist today and
// must only shrink. Fixing a violation requires deleting its entry; adding a
// new cross-layer import fails CI. Do not add entries without a TASK_POOL id.
// ============================================================================

import 'dart:io';

/// (rule id, file) pairs that are still tolerated. Keep this list shrinking.
const Map<String, Set<String>> knownViolations = {
  // Bottom sheets that call the network layer directly (APP-04).
  'base_widget->network': {
    'lib/base_widget/chat_bottom_sheet.dart',
    'lib/base_widget/collar_bottom/collar_bottom_sheet.dart',
    'lib/base_widget/collar_bottom/detach_device_bottom_sheet.dart',
  },
  // Bottom sheets that read global stores directly (APP-11).
  'base_widget->data': {
    'lib/base_widget/chat_bottom_sheet.dart',
    'lib/base_widget/collar_bottom/detach_device_bottom_sheet.dart',
    'lib/base_widget/logout_bottom_sheet.dart',
    'lib/base_widget/pet_bottom_sheet.dart',
    'lib/base_widget/user_pet_bottom_sheet.dart',
  },
  // Models that read global state (APP-05 / APP-11).
  'model->ui-or-data': {
    'lib/model/chat_info.dart',
    'lib/model/pet_info.dart',
  },
  // Network layer importing UI widgets (APP-04).
  'network->ui': {
    'lib/network/composer/f_composer.dart',
    'lib/network/service/f_service.dart',
  },
};

String normalize(String from, String uri) {
  if (uri.startsWith('package:followcat/')) {
    return 'lib/${uri.substring('package:followcat/'.length)}';
  }
  if (uri.startsWith('package:') || uri.startsWith('dart:')) return uri;
  final dir = File(from).parent.path;
  final parts = <String>[];
  for (final segment in '$dir/$uri'.split('/')) {
    if (segment == '.' || segment.isEmpty) continue;
    if (segment == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else {
      parts.add(segment);
    }
  }
  return parts.join('/');
}

String? ruleFor(String file, String target) {
  if (file.startsWith('lib/base_widget/') &&
      target.startsWith('lib/network/')) {
    return 'base_widget->network';
  }
  if (file.startsWith('lib/base_widget/') && target.startsWith('lib/data/')) {
    return 'base_widget->data';
  }
  if (file.startsWith('lib/model/') &&
      (target.startsWith('lib/data/') ||
          target.startsWith('lib/page/') ||
          target.startsWith('lib/base_widget/'))) {
    return 'model->ui-or-data';
  }
  if (file.startsWith('lib/network/') &&
      (target.startsWith('lib/base_widget/') ||
          target.startsWith('lib/page/'))) {
    return 'network->ui';
  }
  if (file != 'lib/main.dart' && target == 'lib/main.dart') {
    return 'main.dart-fan-in';
  }
  if (target.startsWith('package:get/')) return 'package:get';
  return null;
}

final importRe = RegExp(r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
    multiLine: true);

void main() {
  final violations = <String, Set<String>>{};
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((f) => f.path)
      .toList()
    ..sort();

  for (final file in files) {
    final source = File(file).readAsStringSync();
    for (final match in importRe.allMatches(source)) {
      final target = normalize(file, match.group(1)!);
      final rule = ruleFor(file, target);
      if (rule != null) violations.putIfAbsent(rule, () => {}).add(file);
    }
  }

  final problems = <String>[];
  violations.forEach((rule, files) {
    final known = knownViolations[rule] ?? const <String>{};
    for (final f in files.difference(known)) {
      problems.add('NEW $rule: $f');
    }
    for (final f in known.difference(files)) {
      problems.add('STALE allowlist $rule: $f (violation is gone — delete it)');
    }
  });

  if (problems.isEmpty) {
    stdout.writeln('arch_check: OK (${files.length} Dart files, '
        '${violations.values.fold<int>(0, (a, b) => a + b.length)} known violations)');
    return;
  }
  stderr.writeln('arch_check: ${problems.length} problem(s)\n');
  for (final p in problems) {
    stderr.writeln('  $p');
  }
  stderr.writeln(
      '\nRules: base_widget/ and model/ must not depend on network/ or '
      'data/; network/ must not depend on UI; nothing may import main.dart.');
  exit(1);
}
