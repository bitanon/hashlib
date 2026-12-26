// Copyright (c) 2023, Sudipto Chandra
// All rights reserved. Check LICENSE file for details.

import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:test/test.dart';

import 'utils.dart';

final tests = {
  "": "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  "a": "ca978112ca1bbdcafac231b39a23dc4da786eff8147c4e72b9807785afee48bb",
  "abc": "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq":
      "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1",
  "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789":
      "db4bfcbd4da0cd85a60c3c37d3fbd8805c77f15fc6b1fdfe614ee0a7c8fdb4c0",
  "12345678901234567890123456789012345678901234567890123456789012345678901234567890":
      "f371bc4a311f2b009eef952dd83ca80e2b60026c8e935592d0f9c308453c813e",
  "The quick brown fox jumps over the lazy dog":
      "d7a8fbb307d7809469ca9abcb0082e4f8d5651e46d3cdb762d02d0bf37c9e592",
  "The quick brown fox jumps over the lazy cog":
      "e4c4d8f3bf76b692de791a173e05321150f7a345b46484fe427f6acc7ecc81be",
  List.filled(512, "a").join():
      "471be6558b665e4f6dd49f1184814d1491b0315d466beea768c153cc5500c836",
  List.filled(128, "a").join():
      "6836cf13bac400e9105071cd6af47084dfacad4e5e302c94bfed24e013afb73e",
  List.filled(513, "a").join():
      "02425c0f5b0dabf3d2b9115f3f7723a02ad8bcfb1534a0d231614fd42b8188f6",
  List.filled(511, "a").join():
      "058fc5084b6355a06099bfef3de8e360344046dc5a47026de47470b9aabb5bfd",
  // List.filled(1000000, "a").join():
  //     "cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0",
};

void main() {
  group('SHA-256 known answers', () {
    test('with empty string', () {
      expect(sha256sum(""), tests[""]);
    });

    test('with single letter', () {
      expect(sha256sum("a"), tests["a"]);
    });

    test('with few letters', () {
      expect(sha256sum("abc"), tests["abc"]);
    });

    test('with string of length 511', () {
      var key = tests.keys.firstWhere((x) => x.length == 511);
      var value = tests[key]!;
      expect(sha256sum(key), value);
    });

    test('with known cases', () {
      tests.forEach((key, value) {
        expect(sha256sum(key), value);
      });
    });

    test('a string is UTF-8 by default', () {
      // Python: hashlib.sha256('ł'.encode()).hexdigest()
      const hash =
          '6bd022e87d92407bdc51339598d8578ce666e8f33dcce747bfdebae2b5d9459b';
      expect(sha256sum('ł'), hash);
      expect(sha256.string('ł').hex(), hash);
      expect(sha256.string('ł', Codecs.utf8).hex(), hash);
    });

    test('a string stream is UTF-8 by default, across chunks', () async {
      // Python: hashlib.sha256('😀'.encode()).hexdigest(); the two UTF-16
      // halves of the emoji arrive in separate chunks.
      final chunks = Stream.fromIterable(['\uD83D', '\uDE00']);
      expect((await sha256.stringStream(chunks)).hex(),
          'f0443a342c5ef54783a111b51ba56c938e474c32324d90c3a60c9c8e3a37e2d9');
    });
  });

  group('SHA-256 rejection', () {
    test('an unpaired surrogate throws instead of hashing as U+FFFD', () async {
      expect(
          () => sha256.string('a\uD800b'),
          throwsWith<FormatException>(
              'FormatException: Invalid surrogate pair at 2'));
      expect(
          () => sha256sum('\uDC00'),
          throwsWith<FormatException>(
              'FormatException: Unpaired low surrogate at 0'));
      final dangling = Stream.fromIterable(['a', '\uD83D']);
      expect(
          sha256.stringStream(dangling),
          throwsWith<FormatException>(
              'FormatException: Unpaired high surrogate at 0'));
    });

    // The block is read without bounds checks, so an offset that does not
    // leave 64 bytes in it is refused before any byte is read.
    test(r'$update throws for an offset without 64 bytes after it', () {
      final sink = sha256.createSink();
      expect(
          () => sink.$update(Uint8List(128), -1),
          throwsWith<RangeError>('RangeError (offset): Invalid value: '
              'Not in inclusive range 0..64: -1'));
      expect(
          () => sink.$update(Uint8List(128), 65),
          throwsWith<RangeError>('RangeError (offset): Invalid value: '
              'Not in inclusive range 0..64: 65'));
      expect(
          () => sink.$update(Uint8List(63)),
          throwsWith<RangeError>('RangeError (offset): Invalid value: '
              'Valid value range is empty: 0'));
    });

    // The digest of the 64 bytes 0 to 63, from Python's hashlib. On the VM
    // no other test reaches the block function: `add` reads its own way.
    test(r'$update hashes a block of any list, at an offset', () {
      final block = List<int>.generate(64, (i) => i);
      final inputs = <List<int>>[
        Uint8List.fromList([9, ...block]),
        [9, for (final b in block) b + 512],
      ];
      for (final input in inputs) {
        final sink = sha256.createSink();
        sink.$update(input, 1);
        sink.messageLength = 64;
        expect(
            sink.digest().hex(),
            'fdeab9acf3710362bd2658cdc9a29e8f'
            '9c757fcf9811603a8c447cd1d9151108',
            reason: '${input.runtimeType}');
      }
    });
  });

  group('SHA-256 paths agree', () {
    test('with stream', () async {
      for (final entry in tests.entries) {
        final stream = Stream.fromIterable(
                List.generate(1 + (entry.key.length >>> 3), (i) => i << 3))
            .map((e) => entry.key.substring(e, min(entry.key.length, e + 8)))
            .map((s) => s.codeUnits);
        final result = await sha256.bind(stream).first;
        expect(result.hex(), entry.value);
      }
    });

    test('input types agree: sha256.convert(b).hex()', () {
      expectInputTypesAgree((b) => sha256.convert(b).hex());
    });

    // Whole blocks are read in place, at the offset of the view plus the
    // start of the range.
    test('ranges of a view, in pieces of any size, agree with one call', () {
      final big = Uint8List.fromList(
          List<int>.generate(900, (i) => (i * 131 + 7) & 255));
      final view = Uint8List.view(big.buffer, 3, 880);
      final expected = sha256.convert(Uint8List.fromList(view)).hex();
      for (final step in [1, 17, 64, 200, 333, 880]) {
        final sink = sha256.createSink();
        for (int i = 0; i < 880; i += step) {
          sink.add(view, i, i + step > 880 ? 880 : i + step);
        }
        expect(sink.digest().hex(), expected, reason: 'step: $step');
      }
    });
  });
}
