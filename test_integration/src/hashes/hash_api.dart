import 'package:hashlib/hashlib.dart';

import '../harness.dart';

/// Runs every [HashBase] entry point of [algo] and its `<name>sum` shortcut,
/// and checks that each gives a [bytes]-long digest and that they agree.
void hashApi(
  HashBase algo,
  int bytes, {
  String Function(String input)? sum,
}) {
  final label = algo.name;
  final hex = run(label, () => algo.string(text).hex());
  if (hex == null) return;

  final sink = algo.createSink();
  for (int i = 0; i < data.length; i += 61) {
    sink.add(data, i, i + 61 < data.length ? i + 61 : data.length);
  }
  final paths = [
    hex.length == bytes * 2,
    algo.convert(text.codeUnits).hex() == hex,
    algo.hex(text.codeUnits) == hex,
    sum == null || sum(text) == hex,
    sink.digest().isEqual(algo.convert(data)),
  ];
  if (paths.contains(false)) check('$label entry points', paths, 'all true');
}
