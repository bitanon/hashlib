// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:test/test.dart';
import 'package:xxh3/xxh3.dart' as xxh3pkg;

// Differential tests of XXH3 (64-bit) against package:xxh3.
void main() {
  group('xxh3 package comparison', () {
    // every short-input path, and around the stripe and block boundaries
    final lengths = [
      for (int i = 0; i <= 260; ++i) i,
      for (final b in [1024, 2048]) ...[
        b - 65,
        b - 64,
        b - 1,
        b,
        b + 1,
        b + 64
      ],
      5000, 65537, //
    ];

    test('without a seed', () {
      for (final n in lengths) {
        final data = Uint8List.fromList(randomBytes(n));
        expect(xxh3.convert(data).number(), xxh3pkg.xxh3(data),
            reason: 'Message length: $n');
      }
    });

    test('with a seed', () {
      // seeds that also fit in a web integer
      for (final seed in [1, 0x7FFFFFFF, 0x123456789ABCD]) {
        for (final n in lengths) {
          final data = Uint8List.fromList(randomBytes(n));
          expect(xxh3.withSeed(seed).convert(data).number(),
              xxh3pkg.xxh3(data, seed: seed),
              reason: 'Seed: $seed, message length: $n');
        }
      }
    });

    test('streamed in unaligned chunks, Uint8List and List<int> mixed', () {
      // Uint8List chunks are hashed in place; the block before the final one
      // must leave its last bytes where the final stripe is read from.
      for (final n in [1023, 1024, 1025, 1024 + 63, 2047, 2049, 3000, 5000]) {
        final data = Uint8List.fromList(randomBytes(n));
        for (final step in [1, 63, 100, 1024, 1025, 2000]) {
          final sink = xxh3.createSink();
          for (int i = 0, c = 0; i < n; i += step, c++) {
            final j = i + step < n ? i + step : n;
            if (c % 3 == 2) {
              sink.add(data.sublist(i, j).toList());
            } else {
              sink.add(Uint8List.sublistView(data, i, j));
            }
          }
          expect(sink.digest().number(), xxh3pkg.xxh3(data),
              reason: 'Message length: $n, chunk size: $step');
        }
      }
    });

    test('with a secret, up to 240 bytes', () {
      // Above 240 bytes, package:xxh3 ignores a custom secret unless a seed
      // is also given, so only the short and mid-size paths are compared.
      final secret = Uint8List.fromList(randomBytes(192));
      for (final n in lengths.where((n) => n <= 240)) {
        final data = Uint8List.fromList(randomBytes(n));
        expect(xxh3.withSecret(secret).convert(data).number(),
            xxh3pkg.xxh3(data, secret: secret),
            reason: 'Message length: $n');
      }
    });
  });
}
