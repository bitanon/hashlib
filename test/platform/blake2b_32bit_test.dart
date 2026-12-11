// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

@Tags(['vm-only'])
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/src/algorithms/blake2/blake2b_32bit.dart' as web;
import 'package:hashlib/src/algorithms/blake2/blake2b_64bit.dart' as native;
import 'package:hashlib/src/core/block_hash.dart';
import 'package:test/test.dart';

import '../utils.dart';

// The 32-bit BLAKE2b implementation (`blake2b_32bit.dart`) is what the web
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

  group('32-bit BLAKE2b matches the 64-bit implementation', () {
    test('every digest size', () {
      for (int size = 1; size <= 64; size++) {
        final data = _bytes(random, random.nextInt(400));
        expect(
          _whole(web.Blake2bHash(size), data),
          _whole(native.Blake2bHash(size), data),
          reason: 'size: $size, length: ${data.length}',
        );
      }
    });

    test('input lengths 0..300, 1000, 1024, 5000', () {
      for (final n in lengths) {
        final data = _bytes(random, n);
        expect(
          _whole(web.Blake2bHash(64), data),
          _whole(native.Blake2bHash(64), data),
          reason: 'length: $n',
        );
      }
    });

    test('streamed in random chunks of Uint8List and List<int>', () {
      for (final n in lengths) {
        final data = _bytes(random, n);
        final seed = random.nextInt(1 << 30);
        expect(
          _streamed(web.Blake2bHash(64), data, Random(seed)),
          _streamed(native.Blake2bHash(64), data, Random(seed)),
          reason: 'length: $n',
        );
      }
    });

    test('with key, salt and personalization', () {
      for (int i = 0; i < 200; i++) {
        final size = random.nextInt(64) + 1;
        final key = _bytes(random, random.nextInt(65));
        final salt = random.nextBool() ? _bytes(random, 16) : null;
        final aad = random.nextBool() ? _bytes(random, 16) : null;
        final data = _bytes(random, random.nextInt(600));
        expect(
          _whole(web.Blake2bHash(size, key: key, salt: salt, aad: aad), data),
          _whole(
            native.Blake2bHash(size, key: key, salt: salt, aad: aad),
            data,
          ),
          reason: 'size: $size, key: ${key.length}, length: ${data.length}',
        );
      }
    });

    test('rejects the parameters the 64-bit implementation rejects', () {
      for (final (create, message) in <(void Function(), String)>[
        (() => web.Blake2bHash(0), 'The digest size must be between 1 and 64'),
        (() => web.Blake2bHash(65), 'The digest size must be between 1 and 64'),
        (
          () => web.Blake2bHash(32, key: List.filled(65, 1)),
          'The key should not be greater than 64 bytes',
        ),
        (
          () => web.Blake2bHash(32, salt: List.filled(15, 1)),
          'The valid length of salt is 16 bytes',
        ),
        (
          () => web.Blake2bHash(32, aad: List.filled(17, 1)),
          'The valid length of personalization is 16 bytes',
        ),
      ]) {
        expect(
            create, throwsWith<ArgumentError>('Invalid argument(s): $message'));
      }
      expect(
          () => native.Blake2bHash(32, key: List.filled(65, 1)),
          throwsWith<ArgumentError>(
              'Invalid argument(s): The key should not be greater than 64 bytes'));
    });

    test('reset restores the keyed initial state', () {
      final key = _bytes(random, 32);
      final data = _bytes(random, 1000);
      final sink = web.Blake2bHash(32, key: key);
      final first = _whole(sink, data);
      sink.reset();
      expect(_whole(sink, data), first);
      expect(first, _whole(native.Blake2bHash(32, key: key), data));
    });
  });
}
