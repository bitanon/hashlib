// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/whirlpool/whirlpool_32bit.dart' as web;
import 'package:hashlib/src/algorithms/whirlpool/whirlpool_64bit.dart'
    as native;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

import '../utils.dart';

// The 32-bit Whirlpool implementation (`whirlpool_32bit.dart`) is what the
// web runs. It only uses 32-bit operations, so it also runs on the VM, where
// it can be compared directly against the 64-bit implementation.

String _hex(BlockHashSink sink, List<int> data) {
  sink.add(data);
  return sink.digest().hex();
}

void main() {
  final random = Random(42);
  final lengths = [
    ...[for (int i = 0; i <= 300; i++) i],
    1000, 1024, 5000, //
  ];

  group('32-bit Whirlpool matches the 64-bit implementation', () {
    test('random inputs', () {
      for (final n in lengths) {
        final data = List<int>.generate(n, (_) => random.nextInt(256));
        expect(
          _hex(web.WhirlpoolHash(), data),
          _hex(native.WhirlpoolHash(), data),
          reason: 'length: $n',
        );
      }
    });

    test('ISO/IEC 10118-3 vector "abc"', () {
      expect(
        _hex(web.WhirlpoolHash(), 'abc'.codeUnits),
        '4e2448a4c6f486bb16b6562c73b4020bf3043e3a731bce721ae1b303d97e6d4c'
        '7181eebdb6c57e277d0e34957114cbd6c797fc9d95d8b582d225292076d4eef5',
      );
    });

    test('reset restores the initial state', () {
      final data = List<int>.generate(1000, (_) => random.nextInt(256));
      final sink = web.WhirlpoolHash();
      final first = _hex(sink, data);
      sink.reset();
      expect(_hex(sink, data), first);
    });

    test('the chaining state matches after a block', () {
      final data = List<int>.generate(64, (_) => random.nextInt(256));
      final web32 = web.WhirlpoolHash()..add(data);
      final native64 = native.WhirlpoolHash()..add(data);
      expect(web32, isA<ChainingStateSink>());
      expect(native64, isA<ChainingStateSink>());
      expect(web32.state, native64.state);
    });

    test('rejects the offsets the 64-bit implementation rejects', () {
      final cases = {
        (Uint8List(128), -1): 'Not in inclusive range 0..64: -1',
        (Uint8List(128), 65): 'Not in inclusive range 0..64: 65',
        (Uint8List(63), 0): 'Valid value range is empty: 0',
      };
      cases.forEach((input, message) {
        final (block, offset) = input;
        for (final BlockHashSink sink in [
          web.WhirlpoolHash(),
          native.WhirlpoolHash()
        ]) {
          expect(
              () => sink.$update(block, offset),
              throwsWith<RangeError>(
                  'RangeError (offset): Invalid value: $message'),
              reason: '${sink.runtimeType} at $offset');
        }
      });
    });
  });
}
