// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/streebog/streebog_32bit.dart' as web;
import 'package:hashlib/src/algorithms/streebog/streebog_64bit.dart' as native;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

import '../utils.dart';

// The 32-bit Streebog implementation (`streebog_32bit.dart`) is what the web
// runs. It only uses 32-bit operations, so it also runs on the VM, where it
// can be compared directly against the 64-bit implementation.

List<int> _bytes(Random random, int n) =>
    List<int>.generate(n, (_) => random.nextInt(256));

/// Feeds [data] in random chunks, alternating `Uint8List` and `List<int>`.
String _streamed(BlockHashSink sink, List<int> data, Random random) {
  for (int i = 0; i < data.length;) {
    final n = min(data.length - i, random.nextInt(300) + 1);
    final part = data.sublist(i, i + n);
    sink.add(random.nextBool() ? Uint8List.fromList(part) : part);
    i += n;
  }
  return sink.digest().hex();
}

String _whole(BlockHashSink sink, List<int> data) {
  sink.add(data);
  return sink.digest().hex();
}

void main() {
  final random = Random(42);
  final lengths = [
    ...[for (int i = 0; i <= 300; i++) i],
    1000, 1024, 5000, //
  ];

  group('32-bit Streebog matches the 64-bit implementation', () {
    for (final size in [32, 64]) {
      test('Streebog-${size << 3}: input lengths 0..300, 1000, 1024, 5000', () {
        for (final n in lengths) {
          final data = _bytes(random, n);
          expect(
            _whole(web.StreebogHash(size), data),
            _whole(native.StreebogHash(size), data),
            reason: 'length: $n',
          );
        }
      });

      test('Streebog-${size << 3}: streamed in random chunks', () {
        for (final n in lengths) {
          final data = _bytes(random, n);
          final seed = random.nextInt(1 << 30);
          expect(
            _streamed(web.StreebogHash(size), data, Random(seed)),
            _streamed(native.StreebogHash(size), data, Random(seed)),
            reason: 'length: $n',
          );
        }
      });
    }

    test('carries through every word of the block sum', () {
      // all-0xFF blocks make every addition into Sigma carry
      final data = List<int>.filled(64 * 5 + 7, 0xFF);
      for (final size in [32, 64]) {
        expect(
          _whole(web.StreebogHash(size), data),
          _whole(native.StreebogHash(size), data),
        );
      }
    });

    test('rejects the digest lengths the 64-bit implementation rejects', () {
      for (final n in [0, 31, 33, 48, 63, 65]) {
        expect(
            () => web.StreebogHash(n),
            throwsWith<ArgumentError>(
                'Invalid argument (hashLength): The digest length must be 32 or 64: $n'));
        expect(
            () => native.StreebogHash(n),
            throwsWith<ArgumentError>(
                'Invalid argument (hashLength): The digest length must be 32 or 64: $n'));
      }
    });

    test('reset restores the initial state', () {
      final data = _bytes(random, 1000);
      for (final size in [32, 64]) {
        final sink = web.StreebogHash(size);
        final first = _whole(sink, data);
        sink.reset();
        expect(_whole(sink, data), first);
        expect(first, _whole(native.StreebogHash(size), data));
      }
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
          web.StreebogHash(64),
          native.StreebogHash(64)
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
