// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/xxh3/xxh3_128_32bit.dart' as w128;
import 'package:hashlib/src/algorithms/xxh3/xxh3_128_64bit.dart' as n128;
import 'package:hashlib/src/algorithms/xxh3/xxh3_64_32bit.dart' as w3;
import 'package:hashlib/src/algorithms/xxh3/xxh3_64_64bit.dart' as n3;
import 'package:hashlib/src/algorithms/xxh64/xxh64_32bit.dart' as w64;
import 'package:hashlib/src/algorithms/xxh64/xxh64_64bit.dart' as n64;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

import '../utils.dart';

import '../xxh3_test.dart' as xxh3_vectors;

// The 32-bit implementations (`*_32bit.dart`) are what the web runs. They
// only use 32-bit operations, so they also run on the VM, where they can be
// compared directly against the 64-bit implementations and the fixtures.

String _hex(BlockHashSink sink, List<int> data) {
  sink.add(data);
  return sink.digest().hex();
}

List<String> _readLines(String filename) {
  final file = File(Directory('test/fixtures/$filename').absolute.path);
  return file.readAsStringSync().split(RegExp(r'(\r)?\n'));
}

void _checkFixture(String filename, BlockHashSink Function() create) {
  final text = _readLines('long.txt').join('\n').codeUnits;
  for (final line in _readLines(filename)) {
    final parts = line.split(',');
    if (parts.length != 2) continue;
    final len = int.parse(parts[0]);
    if (len > 1500) break;
    expect(_hex(create(), text.take(len).toList()), parts[1],
        reason: 'length: $len');
  }
}

void main() {
  final lengths = [
    ...[for (int i = 0; i <= 300; i++) i],
    511, 512, 1023, 1024, 1025, 2240, 2243, 5000, //
  ];
  const seeds = [
    0,
    1,
    -1,
    0x9E3779B1,
    0x7FFFFFFFFFFFFFFF,
    -0x8000000000000000,
    -0x123456789ABCDEF,
  ];

  group('32-bit xxHash matches the 64-bit implementation', () {
    final random = Random(42);
    List<int> bytes(int n) => List<int>.generate(n, (_) => random.nextInt(256));

    test('xxh64', () {
      for (final seed in seeds) {
        for (final n in lengths) {
          final data = bytes(n);
          expect(
            _hex(w64.XXHash64Sink(seed), data),
            _hex(n64.XXHash64Sink(seed), data),
            reason: 'seed: $seed, length: $n',
          );
        }
      }
    });

    test('xxh3 with a seed', () {
      for (final seed in seeds) {
        for (final n in lengths) {
          final data = bytes(n);
          expect(
            _hex(w3.XXH3Sink64bit(seed: seed), data),
            _hex(n3.XXH3Sink64bit(seed: seed), data),
            reason: 'seed: $seed, length: $n',
          );
        }
      }
    });

    test('xxh128 with a seed', () {
      for (final seed in seeds) {
        for (final n in lengths) {
          final data = bytes(n);
          expect(
            _hex(w128.XXH3Sink128bit(seed: seed), data),
            _hex(n128.XXH3Sink128bit(seed: seed), data),
            reason: 'seed: $seed, length: $n',
          );
        }
      }
    });

    test('xxh3 and xxh128 with a secret', () {
      // Include secret lengths that are not a multiple of 8.
      for (final size in [136, 137, 139, 143, 147, 150, 192, 256]) {
        final secret = bytes(size);
        for (final n in lengths) {
          final data = bytes(n);
          expect(
            _hex(w3.XXH3Sink64bit(secret: secret), data),
            _hex(n3.XXH3Sink64bit(secret: secret), data),
            reason: 'xxh3 secret: $size, length: $n',
          );
          expect(
            _hex(w128.XXH3Sink128bit(secret: secret), data),
            _hex(n128.XXH3Sink128bit(secret: secret), data),
            reason: 'xxh128 secret: $size, length: $n',
          );
        }
      }
    });

    test('xxh3 and xxh128 hash a Uint8List at every byte offset', () {
      // The 64-bit sinks read 8-byte-aligned Uint8List input in place
      // through a Uint64List view and copy unaligned input into the buffer.
      for (final size in [147, 192]) {
        final secret = bytes(size);
        for (final n in [1025, 2049, 5000]) {
          final backing = Uint8List.fromList(bytes(n + 8));
          for (int offset = 0; offset < 8; offset++) {
            final data = Uint8List.sublistView(backing, offset, offset + n);
            final plain = data.toList();
            expect(
              _hex(n3.XXH3Sink64bit(secret: secret), data),
              _hex(w3.XXH3Sink64bit(secret: secret), plain),
              reason: 'xxh3 secret: $size, length: $n, offset: $offset',
            );
            expect(
              _hex(n128.XXH3Sink128bit(secret: secret), data),
              _hex(w128.XXH3Sink128bit(secret: secret), plain),
              reason: 'xxh128 secret: $size, length: $n, offset: $offset',
            );
          }
        }
      }
    });

    test('xxh3 and xxh128 one-shot paths match the 64-bit implementation', () {
      // A secret replaces the seed, so a seed given with one is ignored.
      final secret = bytes(147);
      for (final seed in seeds) {
        for (final n in lengths) {
          final data = bytes(n);
          final reason = 'seed: $seed, length: $n';
          expect(w3.XXH3Sink64bit.bytesOf(data, seed, null),
              n3.XXH3Sink64bit.bytesOf(data, seed, null),
              reason: reason);
          expect(w3.XXH3Sink64bit.codeOf(data, seed, null),
              n3.XXH3Sink64bit.codeOf(data, seed, null),
              reason: reason);
          expect(w128.XXH3Sink128bit.bytesOf(data, seed, null),
              n128.XXH3Sink128bit.bytesOf(data, seed, null),
              reason: reason);
          expect(w3.XXH3Sink64bit.codeOf(data, seed, secret),
              n3.XXH3Sink64bit.codeOf(data, 0, secret),
              reason: 'secret, $reason');
          expect(w128.XXH3Sink128bit.bytesOf(data, seed, secret),
              n128.XXH3Sink128bit.bytesOf(data, 0, secret),
              reason: 'secret, $reason');
        }
      }
    });

    test('xxh3 and xxh128 reject a short secret', () {
      const message =
          'Invalid argument(s): The secret length must be at least 136';
      final secret = bytes(135);
      final calls = <String, Object Function()>{
        'w3': () => w3.XXH3Sink64bit(secret: secret),
        'n3': () => n3.XXH3Sink64bit(secret: secret),
        'w128': () => w128.XXH3Sink128bit(secret: secret),
        'n128': () => n128.XXH3Sink128bit(secret: secret),
        'w3 one-shot': () => w3.XXH3Sink64bit.codeOf([1], 0, secret),
        'n3 one-shot': () => n3.XXH3Sink64bit.codeOf([1], 0, secret),
        'w128 one-shot': () => w128.XXH3Sink128bit.bytesOf([1], 0, secret),
        'n128 one-shot': () => n128.XXH3Sink128bit.bytesOf([1], 0, secret),
      };
      calls.forEach((name, call) {
        expect(call, throwsWith<ArgumentError>(message), reason: name);
      });
    });

    test('reset restores the initial state', () {
      final data = bytes(1000);
      final sinks = <BlockHashSink>[
        w64.XXHash64Sink(7),
        w3.XXH3Sink64bit(seed: 7),
        w128.XXH3Sink128bit(seed: 7),
      ];
      for (final sink in sinks) {
        final first = _hex(sink, data);
        sink.reset();
        expect(_hex(sink, data), first, reason: sink.runtimeType.toString());
      }
    });
  });

  group('32-bit xxHash matches the fixtures', () {
    test('xxh64', () {
      _checkFixture('xxh64.csv', () => w64.XXHash64Sink(0));
    });
    test('xxh3-64', () {
      _checkFixture('xxh3_64.csv', () => w3.XXH3Sink64bit(seed: 0));
    });
    test('xxh3-128', () {
      _checkFixture('xxh3_128.csv', () => w128.XXH3Sink128bit(seed: 0));
    });
  });

  group('32-bit xxh3 with a 147-byte secret over long inputs', () {
    // The same vectors also run against the 64-bit implementation in
    // xxh3_test.dart. Expected values come from
    // the reference C implementation (libxxhash 0.8.4, bundled with Python's
    // `xxhash` 4.1.0), called through ctypes:
    //
    //   lib = ctypes.CDLL(<xxhash package dir>/_xxhash*.so)
    //   lib.XXH3_64bits_withSecret(data[:n], n, secret, 147)
    //   lib.XXH3_128bits_withSecret(data[:n], n, secret, 147)
    //
    // with `data` and `secret` as defined in xxh3_test.dart.
    final cases = xxh3_vectors.cases;
    final secret = xxh3_vectors.secret;
    const expected = {
      403: ['14546019124d43b8', 'e14eedf084a487f314546019124d43b8'],
      512: ['7564693dd526e28d', '918c0f2c7656ab6d7564693dd526e28d'],
      2048: ['d32e975821d6519f', 'e862d841c07049afd32e975821d6519f'],
      2243: ['27bdd19f2d168989', '28df4435469a029f27bdd19f2d168989'],
    };
    expected.forEach((n, hex) {
      final data = cases.take(n).toList();
      test('xxh3, length = $n', () {
        expect(_hex(w3.XXH3Sink64bit(secret: secret), data), hex[0]);
      });
      test('xxh128, length = $n', () {
        expect(_hex(w128.XXH3Sink128bit(secret: secret), data), hex[1]);
      });
    });
  });
}
