// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/random.dart';
import 'package:uuid/data.dart' as uuid_data;
import 'package:uuid/uuid.dart' as uuid_pkg;

import 'package:microbench/microbench.dart';

import '_common.dart';

const _dns = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';
const _name = 'www.example.com';

// v1 and v6 get the same node and clock sequence on both sides, and the time
// of the call: package:uuid otherwise keeps them per instance while hashlib
// draws them per id, and its counter throws past 10M ids per second.
const _node = 0x0123456789AB;
const _nodeBytes = [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB];
const _clockSeq = 0x1234;

/// One UUID string of [version] per run. Both libraries draw v4 and v7 from
/// the platform's secure generator.
class HashlibBenchmark extends SyncBenchmark {
  final int version;

  HashlibBenchmark(this.version) : super('hashlib', 0);

  @override
  Object? run() => switch (version) {
        1 => uuid.v1(utc: DateTime.now(), node: _node, clockSeq: _clockSeq),
        4 => uuid.v4(),
        5 => uuid.v5(namespace: _dns, name: _name),
        6 => uuid.v6(utc: DateTime.now(), node: _node, clockSeq: _clockSeq),
        _ => uuid.v7(),
      };
}

class UuidBenchmark extends SyncBenchmark {
  final int version;
  final _uuid = uuid_pkg.Uuid();

  UuidBenchmark(this.version) : super('uuid', 0);

  @override
  Object? run() {
    switch (version) {
      case 1:
        final now = DateTime.now().microsecondsSinceEpoch;
        return _uuid.v1(
            config: uuid_data.V1Options(
                _clockSeq, now ~/ 1000, (now % 1000) * 10, _nodeBytes, null));
      case 4:
        return _uuid.v4();
      case 5:
        return _uuid.v5(_dns, _name);
      case 6:
        final now = DateTime.now().microsecondsSinceEpoch;
        return _uuid.v6(
            config: uuid_data.V6Options(
                _clockSeq, now ~/ 1000, (now % 1000) * 10, _nodeBytes, null));
      default:
        return _uuid.v7();
    }
  }
}

Future<void> main(List<String> args) => microbench(args, () async {
      await measureTable<String>(
        'UUID',
        ['Per second'],
        (column) => column,
        {
          for (final v in [1, 4, 5, 6, 7])
            'UUID v$v': (_) => [HashlibBenchmark(v), UuidBenchmark(v)],
        },
        metric: Metric.rate,
      );
    });
