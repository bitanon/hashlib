// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/poly1305/poly1305_32bit.dart' as web;
import 'package:hashlib/src/algorithms/poly1305/poly1305_64bit.dart' as native;
import 'package:test/test.dart';

import '../utils.dart';

// The 32-bit Poly1305 implementation (`poly1305_32bit.dart`) is what the web
// runs. It only uses arithmetic that is exact below 2^53, so it also runs on
// the VM, where it can be compared directly against the 64-bit one.

void main() {
  final random = Random(42);
  const lengths = [0, 1, 15, 16, 17, 31, 32, 33, 63, 64, 65, 100, 1000, 4099];

  group('32-bit Poly1305 matches the 64-bit implementation', () {
    test('random keys and messages', () {
      for (int k = 0; k < 300; k++) {
        final key = Uint8List.fromList(
          List.generate(32, (_) => random.nextInt(256)),
        );
        for (final n in lengths) {
          final data = List<int>.generate(n, (_) => random.nextInt(256));
          final a = web.Poly1305Sink(key)..add(data);
          final b = native.Poly1305Sink(key)..add(data);
          expect(a.digest().hex(), b.digest().hex(),
              reason: 'key: $key, length: $n');
        }
      }
    });

    test('saturated keys and messages', () {
      for (final byte in [0x00, 0x01, 0x7f, 0x80, 0xfe, 0xff]) {
        final key = Uint8List.fromList(List.filled(32, byte));
        for (final n in lengths) {
          final data = List<int>.filled(n, 0xff ^ byte);
          final a = web.Poly1305Sink(key)..add(data);
          final b = native.Poly1305Sink(key)..add(data);
          expect(a.digest().hex(), b.digest().hex(),
              reason: 'byte: $byte, length: $n');
        }
      }
    });

    test('the key length must be 32 bytes', () {
      for (int i = 0; i < 64; i++) {
        final key = Uint8List(i);
        if (i == 32) {
          web.Poly1305Sink(key);
        } else {
          expect(
              () => web.Poly1305Sink(key),
              throwsWith<ArgumentError>(
                  'Invalid argument(s): The key length must be 32 bytes'),
              reason: 'length: $i');
        }
      }
    });

    test('reset restores the initial state', () {
      final key = Uint8List.fromList(List.generate(32, (i) => i * 13));
      final data = List<int>.generate(1000, (_) => random.nextInt(256));
      final sink = web.Poly1305Sink(key)..add(data);
      final first = sink.digest().hex();
      sink
        ..reset()
        ..add(data);
      expect(sink.digest().hex(), first);
    });
  });
}
