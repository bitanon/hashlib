// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore: library_annotations
@Tags(['vm-only'])

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/rapidhash/rapidhash_32bit.dart' as w;
import 'package:hashlib/src/algorithms/rapidhash/rapidhash_64bit.dart' as n;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

import 'fixures/rapidhash_vectors.dart';

// The 32-bit implementation is what the web runs. It only uses 32-bit
// operations, so it also runs on the VM, where it can be compared directly
// against the 64-bit implementation and the vectors.

Uint8List _data(int n) {
  final data = Uint8List(n);
  for (int i = 0; i < n; i++) {
    data[i] = (i * 167 + 13) & 0xFF;
  }
  return data;
}

String _hex(BlockHashSink sink, List<int> data) {
  sink.add(data);
  return sink.digest().hex();
}

void main() {
  test('64-bit sink matches the vectors', () {
    for (final v in rapidhashVectors) {
      final seed = v[0] as int;
      final length = v[1] as int;
      expect(_hex(n.RapidhashSink(seed), _data(length)), v[2],
          reason: 'seed: $seed, length: $length');
    }
  });

  test('32-bit sink matches the vectors', () {
    for (final v in rapidhashVectors) {
      final seed = v[0] as int;
      final length = v[1] as int;
      expect(_hex(w.RapidhashSink(seed), _data(length)), v[2],
          reason: 'seed: $seed, length: $length');
    }
  });

  test('64-bit seeds beyond the web range agree between the twins', () {
    // 64-bit seeds are exact only on the VM, so compare the twins there
    const seeds = [0x7FFFFFFFFFFFFFFF, -0x8000000000000000, 0x123456789ABCDEF0];
    for (final seed in seeds) {
      for (final length in [0, 3, 8, 17, 113, 225, 1000]) {
        final data = _data(length);
        expect(_hex(w.RapidhashSink(seed), data),
            _hex(n.RapidhashSink(seed), data),
            reason: 'seed: $seed, length: $length');
      }
    }
  });

  test('a Uint8List at every byte offset matches the 32-bit sink', () {
    // The 64-bit sink reads 8-byte-aligned Uint8List input in place through
    // a Uint64List view and copies unaligned input into the buffer.
    for (final length in [113, 225, 337, 1000, 5000]) {
      final backing = _data(length + 8);
      for (int offset = 0; offset < 8; offset++) {
        final data = Uint8List.sublistView(backing, offset, offset + length);
        expect(_hex(n.RapidhashSink(7), data),
            _hex(w.RapidhashSink(7), data.toList()),
            reason: 'length: $length, offset: $offset');
      }
    }
  });

  test('twins agree on random input split into random chunks', () {
    final rng = Random(42);
    for (int round = 0; round < 300; round++) {
      final length = rng.nextInt(1200);
      final data = Uint8List(length);
      for (int i = 0; i < length; i++) {
        data[i] = rng.nextInt(256);
      }
      final seed = rng.nextInt(1 << 32);
      final one = _hex(n.RapidhashSink(seed), data);
      final a = n.RapidhashSink(seed);
      final b = w.RapidhashSink(seed);
      for (int i = 0; i < length;) {
        final end = min(length, i + 1 + rng.nextInt(300));
        a.add(data.sublist(i, end));
        b.add(data.sublist(i, end));
        i = end;
      }
      expect(a.digest().hex(), one, reason: 'length: $length, seed: $seed');
      expect(b.digest().hex(), one, reason: 'length: $length, seed: $seed');
    }
  });
}
