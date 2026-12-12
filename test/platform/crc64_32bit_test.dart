// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/crc/crc64_builtin_32bit.dart' as web;
import 'package:hashlib/src/algorithms/crc/crc64_builtin_64bit.dart' as native;
import 'package:hashlib/src/algorithms/crc/crc64_tables.dart';
import 'package:test/test.dart';

// The 32-bit CRC-64 path (`crc64_builtin_32bit.dart`) is what the web runs
// for the built-in tables. It only uses 32-bit operations, so it also runs
// on the VM, where it can be compared directly against the 64-bit path.

const tables = {
  'ISO (0x1B)': reflected000000000000001B,
  'ECMA (0x42F0E1EBA9EA3693)': reflected42F0E1EBA9EA3693,
};

void main() {
  final random = Random(42);
  // around the slicing steps, the 64-byte switch to braids and the ends of
  // their 32-byte blocks
  final lengths = [
    ...[for (int i = 0; i <= 140; i++) i],
    ...[for (int i = 248; i <= 300; i++) i],
    1000, 4095, 4096, 4097, 4103, 4104, 9000, //
  ];

  group('32-bit CRC-64 matches the 64-bit implementation', () {
    tables.forEach((name, table) {
      test('$name: code at every length, offset and list type', () {
        for (final n in lengths) {
          final data = List<int>.generate(n, (_) => random.nextInt(256));
          final expected = web.crc64CodeBuiltin(
              0xFFFFFFFF, 0x12345678, 0x9ABCDEF0, 0xFFFFFFFF, table, data);
          for (int offset = 0; offset < 8; offset++) {
            final backing = Uint8List(n + 8)..setAll(offset, data);
            final view = Uint8List.sublistView(backing, offset, offset + n);
            expect(
              native.crc64CodeBuiltin(
                  0xFFFFFFFF, 0x12345678, 0x9ABCDEF0, 0xFFFFFFFF, table, view),
              expected,
              reason: 'length: $n, offset: $offset',
            );
          }
          expect(
            native.crc64CodeBuiltin(
                0xFFFFFFFF, 0x12345678, 0x9ABCDEF0, 0xFFFFFFFF, table, data),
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
          web.crc64UpdateBuiltin(a, table, part, 0, n);
          native.crc64UpdateBuiltin(b, table, part, 0, n);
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
          web.crc64UpdateBuiltin(a, table, data, i, i + n);
          native.crc64UpdateBuiltin(b, table, data, i, i + n);
          expect(b, a, reason: 'after $i + $n bytes');
          i += n;
        }
      });
    });
  });
}
