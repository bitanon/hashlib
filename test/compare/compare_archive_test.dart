// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore_for_file: library_annotations

@Tags(['vm-only'])

import 'package:archive/archive.dart' as archive;
import 'package:hashlib/hashlib.dart';
import 'package:hashlib/random.dart';
import 'package:test/test.dart';

// Differential tests of the checksums against package:archive.
void main() {
  group('archive comparison', () {
    // lengths around Adler-32's 5552-byte reduction block, and some long ones
    final lengths = [
      for (int i = 0; i < 300; ++i) i,
      5551, 5552, 5553, 11104, 11105, 100000, //
    ];

    test('CRC32', () {
      for (final n in lengths) {
        final data = randomBytes(n);
        expect(crc32.convert(data).number(), archive.getCrc32(data),
            reason: 'Message length: $n');
      }
    });

    test('CRC-64/XZ', () {
      const xz = CRC64(CRC64Params.xz);
      for (final n in lengths) {
        final data = randomBytes(n);
        expect(xz.convert(data).number(), archive.getCrc64(data),
            reason: 'Message length: $n');
      }
    });

    test('Adler-32', () {
      for (final n in lengths) {
        final data = randomBytes(n);
        expect(adler32.convert(data).number(), archive.getAdler32(data),
            reason: 'Message length: $n');
        final ones = List<int>.filled(n, 0xFF);
        expect(adler32.convert(ones).number(), archive.getAdler32(ones),
            reason: 'All 0xFF, length: $n');
      }
    });
  });
}
