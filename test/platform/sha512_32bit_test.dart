// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/sha2/sha2.dart';
import 'package:hashlib/src/algorithms/sha2/sha2_1024_32bit.dart' as web;
import 'package:hashlib/src/algorithms/sha2/sha2_1024_64bit.dart' as native;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

import '../utils.dart';

// The 32-bit SHA-512 family implementation (`sha2_1024_32bit.dart`) is what
// the web runs. It only uses 32-bit operations, so it also runs on the VM,
// where it can be compared directly against the 64-bit implementation.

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
  final natives = <String, native.SHA2of1024 Function()>{
    'SHA-384': () => SHA384Hash(),
    'SHA-512': () => SHA512Hash(),
    'SHA-512/224': () => SHA512t224Hash(),
    'SHA-512/256': () => SHA512t256Hash(),
  };
  web.SHA2of1024 webOf(String name) {
    final sink = natives[name]!();
    return web.SHA2of1024(seed: sink.seed, hashLength: sink.hashLength);
  }

  group('32-bit SHA-512 family matches the 64-bit implementation', () {
    for (final name in natives.keys) {
      test(name, () {
        for (final n in lengths) {
          final data = List<int>.generate(n, (_) => random.nextInt(256));
          expect(
            _hex(webOf(name), data),
            _hex(natives[name]!(), data),
            reason: 'length: $n',
          );
        }
      });
    }

    test('reset restores the initial state', () {
      final data = List<int>.generate(1000, (_) => random.nextInt(256));
      final sink = webOf('SHA-512');
      final first = _hex(sink, data);
      sink.reset();
      expect(_hex(sink, data), first);
    });

    test('the chaining state matches after a block', () {
      final data = List<int>.generate(128, (_) => random.nextInt(256));
      final web = webOf('SHA-512')..add(data);
      final native = SHA512Hash()..add(data);
      expect(web, isA<ChainingStateSink>());
      expect(native, isA<ChainingStateSink>());
      expect(web.state, native.state);
    });

    test('rejects the offsets the 64-bit implementation rejects', () {
      final cases = {
        (Uint8List(256), -1): 'Not in inclusive range 0..128: -1',
        (Uint8List(256), 129): 'Not in inclusive range 0..128: 129',
        (Uint8List(127), 0): 'Valid value range is empty: 0',
      };
      cases.forEach((input, message) {
        final (block, offset) = input;
        for (final BlockHashSink sink in [
          webOf('SHA-512'),
          natives['SHA-512']!()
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
