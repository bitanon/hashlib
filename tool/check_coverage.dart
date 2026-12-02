// Fails unless every line in lib/ is covered by the test suite.
//
// Reads coverage/lcov.info (written by scripts/coverage.sh or .bat), prints
// each lib/ file with uncovered lines and their line numbers, and exits with
// code 1 if line coverage is below 100%. CI does not check it, so run this
// after every change to lib/.
//
// Run with: dart run tool/check_coverage.dart [path/to/lcov.info]

import 'dart:io';

void main(List<String> args) {
  final file = File(args.isEmpty ? 'coverage/lcov.info' : args.first);
  if (!file.existsSync()) {
    stderr.writeln('check_coverage: ${file.path} not found. '
        'Run scripts/coverage.sh (or scripts\\coverage.bat) first.');
    exit(2);
  }

  final missed = <String, List<int>>{};
  var total = 0;
  var hit = 0;
  String? source;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      source = line.substring(3);
    } else if (line.startsWith('DA:') && source != null) {
      final parts = line.substring(3).split(',');
      total++;
      if (int.parse(parts[1]) > 0) {
        hit++;
      } else {
        missed.putIfAbsent(source, () => []).add(int.parse(parts[0]));
      }
    }
  }

  if (total == 0) {
    stderr.writeln('check_coverage: no line data in ${file.path}');
    exit(2);
  }

  for (final entry in missed.entries) {
    stdout.writeln('${entry.key}: ${entry.value.join(', ')}');
  }
  final percent = (100 * hit / total).toStringAsFixed(2);
  stdout.writeln('lib/ line coverage: $hit/$total ($percent%)');
  if (hit < total) {
    stderr.writeln('check_coverage: ${total - hit} uncovered lines; '
        'lib/ must stay at 100%.');
    exit(1);
  }
}
