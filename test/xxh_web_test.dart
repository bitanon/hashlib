// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'fixures/xxh_vectors.dart';

// XXH64, XXH3 and XXH128 need 64-bit arithmetic. On the web they run on
// 32-bit implementations (`*_32bit.dart`), selected by conditional import.
// These vectors run on every platform, so the same expectations cover the
// 64-bit implementations on the VM and the 32-bit ones on node, chrome and
// dart2wasm.
List<int> _input(int length) =>
    List<int>.generate(length, (i) => (i * 167 + 13) & 0xFF);

void _check(String name, List<List<Object>> vectors,
    String Function(int, List<int>) fn) {
  group(name, () {
    for (final v in vectors) {
      final seed = v[0] as int;
      final length = v[1] as int;
      test('seed: $seed, length: $length', () {
        expect(fn(seed, _input(length)), v[2]);
      });
    }
  });
}

void main() {
  _check('xxh64', xxh64Vectors, (s, d) => xxh64.withSeed(s).hex(d));
  _check('xxh3', xxh3Vectors, (s, d) => xxh3.withSeed(s).hex(d));
  _check('xxh128', xxh128Vectors, (s, d) => xxh128.withSeed(s).hex(d));

  group('xxHash streaming', () {
    final data = _input(4099);
    for (final algo in [xxh64, xxh3, xxh128]) {
      test('${algo.name} matches one-shot over uneven chunks', () {
        final sink = algo.createSink();
        for (int i = 0, n = 1; i < data.length; i += n, n = n * 3 % 257 + 1) {
          final end = i + n < data.length ? i + n : data.length;
          sink.add(data.sublist(i, end));
        }
        expect(sink.digest().hex(), algo.hex(data));
      });
    }

    // A reset sink used to keep the last 240 bytes of the previous message,
    // so a following message of up to 240 bytes hashed wrong.
    final fixtures = <String, List<List<Object>>>{
      'xxh64': xxh64Vectors,
      'xxh3': xxh3Vectors,
      'xxh128': xxh128Vectors,
    };
    BlockHashSink sinkOf(String name, int seed) => name == 'xxh64'
        ? xxh64.withSeed(seed).createSink()
        : name == 'xxh3'
            ? xxh3.withSeed(seed).createSink()
            : xxh128.withSeed(seed).createSink();
    fixtures.forEach((name, vectors) {
      test('$name sink gives the fixtures after a reset', () {
        for (final v in vectors) {
          final seed = v[0] as int;
          final length = v[1] as int;
          final sink = sinkOf(name, seed);
          sink.add(_input(300));
          sink.digest();
          sink.reset();
          sink.add(_input(length));
          expect(sink.digest().hex(), v[2], reason: '$seed, $length');
        }
      });
    });
  });

  test('xxh32 works on every platform', () {
    expect(xxh32.convert([1, 2, 3]).hex(), isNotEmpty);
  });
}
