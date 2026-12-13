// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/crc/crc64_builtin_32bit.dart' as web;
import 'package:hashlib/src/algorithms/crc/crc64_builtin_64bit.dart' as native;
import 'package:test/test.dart';

// The 32-bit CRC-64 path (`crc64_builtin_32bit.dart`) is what the web runs
// for the built-in polynomials. It only uses 32-bit operations, so it also
// runs on the VM, where it can be compared directly against the 64-bit path.

// the built-in polynomials, by the `iso` flag that picks them
const polynomials = {
  'ISO (0x1B)': true,
  'ECMA (0x42F0E1EBA9EA3693)': false,
};

void main() {
  final random = Random(42);
  // around the slicing steps, the 64-byte switch to braids, the 4096-byte
  // switch to braid tables built for the call, and the ends of their 32-byte
  // blocks
  final lengths = [
    ...[for (int i = 0; i <= 140; i++) i],
    ...[for (int i = 248; i <= 300; i++) i],
    1000, 4095, 4096, 4097, 4103, 4104, 4127, 4128, 4129, 9000, //
  ];

  group('32-bit CRC-64 matches the 64-bit implementation', () {
    polynomials.forEach((name, iso) {
      test('$name: code at every length, offset and list type', () {
        for (final n in lengths) {
          final data = List<int>.generate(n, (_) => random.nextInt(256));
          final expected = web.crc64CodeBuiltin(
              0xFFFFFFFF, 0x12345678, 0x9ABCDEF0, 0xFFFFFFFF, iso, data);
          for (int offset = 0; offset < 8; offset++) {
            final backing = Uint8List(n + 8)..setAll(offset, data);
            final view = Uint8List.sublistView(backing, offset, offset + n);
            expect(
              native.crc64CodeBuiltin(
                  0xFFFFFFFF, 0x12345678, 0x9ABCDEF0, 0xFFFFFFFF, iso, view),
              expected,
              reason: 'length: $n, offset: $offset',
            );
          }
          expect(
            native.crc64CodeBuiltin(
                0xFFFFFFFF, 0x12345678, 0x9ABCDEF0, 0xFFFFFFFF, iso, data),
            expected,
            reason: 'List<int>, length: $n',
          );
        }
      });

      test('$name: update streams in chunks', () {
        final data = List<int>.generate(9000, (_) => random.nextInt(256));
        final a = Uint32List(2), b = Uint32List(2);
        for (int i = 0; i < data.length;) {
          final n = min(data.length - i, random.nextInt(5000) + 1);
          final part = Uint8List.fromList(data.sublist(i, i + n));
          web.crc64UpdateBuiltin(a, iso, part, 0, n);
          native.crc64UpdateBuiltin(b, iso, part, 0, n);
          expect(b, a, reason: 'after $i + $n bytes');
          i += n;
        }
      });

      test('$name: update reads ranges of one buffer', () {
        final data = Uint8List.fromList(
            List<int>.generate(20000, (_) => random.nextInt(256)));
        final a = Uint32List(2), b = Uint32List(2);
        for (int i = 0; i < data.length;) {
          final n = min(data.length - i, random.nextInt(300) + 1);
          web.crc64UpdateBuiltin(a, iso, data, i, i + n);
          native.crc64UpdateBuiltin(b, iso, data, i, i + n);
          expect(b, a, reason: 'after $i + $n bytes');
          i += n;
        }
      });
    });
  });
}
