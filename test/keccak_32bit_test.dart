// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

// ignore: library_annotations
@Tags(['vm-only'])

import 'dart:math';

import 'package:hashlib/src/algorithms/keccak/keccak_32bit.dart' as web;
import 'package:hashlib/src/algorithms/keccak/keccak_64bit.dart' as native;
import 'package:test/test.dart';

// The 32-bit Keccak implementation (`keccak_32bit.dart`) is what the web runs.
// It only uses 32-bit operations, so it also runs on the VM, where it can be
// compared directly against the 64-bit implementation.

void main() {
  final random = Random(42);
  final lengths = [
    ...[for (int i = 0; i <= 300; i++) i],
    1000, 1088, 5000, //
  ];
  // (name, stateSize, paddingByte, outputSize)
  const configs = <List<Object?>>[
    ['SHA3-224', 28, 0x06, null],
    ['SHA3-256', 32, 0x06, null],
    ['SHA3-384', 48, 0x06, null],
    ['SHA3-512', 64, 0x06, null],
    ['Keccak-256', 32, 0x01, null],
    ['Keccak-512', 64, 0x01, null],
    ['SHAKE128/32', 16, 0x1f, 32],
    ['SHAKE128/500', 16, 0x1f, 500],
    ['SHAKE256/64', 32, 0x1f, 64],
    ['SHAKE256/1000', 32, 0x1f, 1000],
  ];

  group('32-bit Keccak matches the 64-bit implementation', () {
    for (final config in configs) {
      final stateSize = config[1] as int;
      final paddingByte = config[2] as int;
      final outputSize = config[3] as int?;
      test(config[0], () {
        for (final n in lengths) {
          final data = List<int>.generate(n, (_) => random.nextInt(256));
          final a = web.KeccakHash(
            stateSize: stateSize,
            paddingByte: paddingByte,
            outputSize: outputSize,
          )..add(data);
          final b = native.KeccakHash(
            stateSize: stateSize,
            paddingByte: paddingByte,
            outputSize: outputSize,
          )..add(data);
          expect(a.digest().hex(), b.digest().hex(), reason: 'length: $n');
        }
      });
    }

    test('reset restores the initial state', () {
      final data = List<int>.generate(1000, (_) => random.nextInt(256));
      final sink = web.KeccakHash(stateSize: 32, paddingByte: 0x06)..add(data);
      final first = sink.digest().hex();
      sink
        ..reset()
        ..add(data);
      expect(sink.digest().hex(), first);
    });

    test('raw permutation used by the random generator', () {
      final a = web.KeccakHash(stateSize: 64, paddingByte: 0);
      final b = native.KeccakHash(stateSize: 64, paddingByte: 0);
      for (int i = 0; i < a.sbuffer.length; i++) {
        a.sbuffer[i] = b.sbuffer[i] = random.nextInt(1 << 32);
      }
      for (int round = 0; round < 10; round++) {
        a.$update();
        b.$update();
        expect(a.sbuffer, equals(b.sbuffer), reason: 'round: $round');
      }
    });
  });
}
