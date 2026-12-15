// Copyright (c) 2026, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:async';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

import 'fixtures/blake3_vectors.dart';

// Vectors: the official BLAKE3 test vectors. The source and file hash are
// listed in test/fixtures/blake3_vectors.dart.

List<int> _input(int length) => List<int>.generate(length, (i) => i % 251);

void main() {
  final key = blake3Key.codeUnits;

  for (final v in blake3Vectors) {
    final length = v.$1;
    final hash = v.$2;
    final keyed = v.$3;
    final derived = v.$4;
    test('hash, length $length', () {
      final input = _input(length);
      expect(blake3.of(131).convert(input).hex(), hash);
      expect(blake3.convert(input).hex(), hash.substring(0, 64));
    });
    test('keyed_hash, length $length', () {
      final input = _input(length);
      expect(blake3.of(131).mac.by(key).convert(input).hex(), keyed);
      expect(blake3.mac.by(key).convert(input).hex(), keyed.substring(0, 64));
    });
    test('derive_key, length $length', () {
      final input = _input(length);
      expect(
        blake3.of(131).deriveKey(blake3Context).convert(input).hex(),
        derived,
      );
      expect(
        blake3.deriveKey(blake3Context).convert(input).hex(),
        derived.substring(0, 64),
      );
    });
  }
  group('BLAKE3 properties', () {
    test('names and properties', () {
      expect(blake3.name, 'BLAKE3');
      expect(blake3.outputLength, 32);
      expect(blake3.of(64).name, 'BLAKE3');
      expect(blake3.of(64).outputLength, 64);
      expect(blake3.mac.name, 'BLAKE3/MAC');
      expect(blake3.mac.outputLength, 32);
      expect(blake3.mac.by(key).name, 'BLAKE3/MAC');
      expect(blake3.deriveKey('x').name, 'BLAKE3/KDF');
      final sink = blake3.of(48).createSink();
      expect(sink.hashLength, 48);
      expect(sink.derivedKeyLength, 48);
    });
  });

  group('BLAKE3 known answers', () {
    test('blake3sum', () {
      final v = blake3Vectors.firstWhere((v) => v.$1 == 8);
      final text = String.fromCharCodes(_input(8));
      expect(blake3sum(text), (v.$2).substring(0, 64));
      expect(
        blake3sum(text, Codecs.utf8, true),
        (v.$2).substring(0, 64).toUpperCase(),
      );
    });

    test('keyed mode verifies its own tag', () {
      final mac = blake3.mac.by(key);
      final tag = mac.sign([1, 2, 3]).bytes;
      expect(mac.verify(tag, [1, 2, 3]), isTrue);
      expect(mac.verify(tag, [1, 2, 4]), isFalse);
    });
  });

  group('BLAKE3 paths agree', () {
    test('streaming over uneven chunks matches one-shot', () {
      for (final v in blake3Vectors) {
        final length = v.$1;
        final input = _input(length);
        for (final modes in [
          blake3.of(131),
          blake3.of(131).mac.by(key),
          blake3.of(131).deriveKey(blake3Context),
        ]) {
          final sink = modes.createSink();
          for (int i = 0, n = 1; i < length; i += n, n = n * 7 % 1500 + 1) {
            sink.add(input.sublist(i, i + n < length ? i + n : length));
          }
          expect(
            sink.digest().hex(),
            modes.convert(input).hex(),
            reason: '${modes.name}, length: $length',
          );
        }
      }
    });

    test('bind matches the official vector', () async {
      final v = blake3Vectors.firstWhere((v) => v.$1 == 8193);
      final input = _input(8193);
      final controller = StreamController<List<int>>();
      final result = blake3.bind(controller.stream).first;
      for (int i = 0; i < input.length; i += 1000) {
        controller.add(input.sublist(i, i + 1000 < 8193 ? i + 1000 : 8193));
      }
      await controller.close();
      expect((await result).hex(), (v.$2).substring(0, 64));
    });

    test('reset restores the initial state', () {
      final input = _input(5000);
      for (final mode in [
        blake3,
        blake3.mac.by(key),
        blake3.deriveKey(blake3Context),
      ]) {
        final sink = mode.createSink()..add(input);
        final first = sink.digest().hex();
        sink
          ..reset()
          ..add(input);
        expect(sink.digest().hex(), first, reason: mode.name);
      }
    });

    test('input types agree: blake3.convert(b).hex()', () {
      expectInputTypesAgree((b) => blake3.convert(b).hex());
    });

    // A key value above 255 spilled into the next byte's bits, so
    // [256, 0, 2, ...] gave the tag of [0, 1, 2, ...].
    test('Blake3Hash.keyed keeps the low byte of each key value', () {
      String tag(List<int> k) =>
          (Blake3Hash.keyed(k)..add([1, 2, 3])).digest().hex();
      final base = List<int>.generate(32, (i) => i); // [0, 1, 2, ...]
      final high = List<int>.of(base)
        ..[0] = 0x100
        ..[1] = 0; // [256, 0, 2, ...]
      final low = List<int>.of(base)..[1] = 0; // [0, 0, 2, ...]
      expect(tag(high), tag(low));
      expect(tag(high), isNot(tag(base)));
      expect(blake3.mac.by(high).convert([1, 2, 3]).hex(), tag(low));
    });
  });

  group('BLAKE3 rejection', () {
    test('the key must be 32 bytes', () {
      for (int i = 0; i < 100; i++) {
        final k = List<int>.filled(i, 7);
        if (i == 32) {
          blake3.mac.by(k).convert([1]);
        } else {
          expect(
              () => blake3.mac.by(k).convert([1]),
              throwsWith<ArgumentError>(
                  'Invalid argument (key): length must be 32 bytes: $i'),
              reason: 'key length: $i');
        }
      }
    });

    test('the output length must be at least 1', () {
      expect(blake3.of(1).convert([1]).bytes.length, 1);
      for (final n in [0, -1]) {
        expect(
            () => blake3.of(n).convert([1]),
            throwsWith<ArgumentError>(
                'Invalid argument (outputLength): must be >= 1: $n'));
      }
    });
  });
}
